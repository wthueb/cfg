{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:
let
  upstreamModule = "${modulesPath}/system";

  cfg = config.system.replaceDependencies;

  # rewriting store paths invalidates Mach-O code signatures, which makes macOS SIGKILL the binaries
  replaceDirectDependencies =
    args:
    let
      replaced = pkgs.replaceDirectDependencies args;
    in
    if args.replacements or [ ] == [ ] then
      replaced
    else
      replaced.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.darwin.autoSignDarwinBinariesHook ];
        buildCommand = old.buildCommand + ''
          signDarwinBinariesIn "$out"
        '';
      });

  graft =
    drv:
    if cfg.replacements == [ ] then
      drv
    else
      (pkgs.replaceDependencies.override { inherit replaceDirectDependencies; }) {
        inherit drv;
        inherit (cfg) replacements cutoffPackages;
      };

  wrappedUpstream =
    {
      config,
      lib,
      pkgs,
      ...
    }@args:
    let
      upstream = import upstreamModule args;
    in
    assert lib.assertMsg (
      builtins.attrNames upstream.config == [ "system" ]
      && builtins.attrNames upstream.config.system == [ "build" ]
      && builtins.attrNames upstream.config.system.build == [ "toplevel" ]
    ) "nix-darwin's ${upstreamModule} changed shape; update modules/darwin/replace-dependencies.nix.";
    upstream
    // {
      _file = upstreamModule;
      config.system.build.toplevel = graft upstream.config.system.build.toplevel;
    };
in
{
  disabledModules = [ upstreamModule ];
  imports = [ wrappedUpstream ];

  options.system.replaceDependencies = {
    replacements = lib.mkOption {
      default = [ ];
      example = lib.literalExpression "[ { oldDependency = pkgs.curl; newDependency = pkgs.unstable.curl; } ]";
      type = lib.types.listOf (
        lib.types.submodule {
          options.oldDependency = lib.mkOption {
            type = lib.types.package;
            description = "The original package to override.";
          };

          options.newDependency = lib.mkOption {
            type = lib.types.package;
            description = "The replacement package.";
          };
        }
      );
      description = ''
        List of packages to override in the system closure without doing a full rebuild.
        The original derivation and replacement derivation must have the same
        name length, and ideally should have close-to-identical directory layout.
      '';
    };

    cutoffPackages = lib.mkOption {
      default = [ ];
      type = lib.types.listOf lib.types.package;
      description = ''
        Packages to which no replacements should be applied.
      '';
    };
  };
}
