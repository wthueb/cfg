{
  config,
  lib,
  options,
  username,
  ...
}:
let
  cfg = config.wthueb.programs.determinate-nix;
in
{
  options.wthueb.programs.determinate-nix = {
    enable = lib.mkEnableOption "Determinate Nix integration";
    distributedBuilds = {
      enable = lib.mkEnableOption "distributed builds using remote builders";
      machines = lib.mkOption {
        inherit (options.determinateNix.buildMachines) type;
        default = [ ];
        description = "Remote builders to use for distributed builds.";
      };
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        determinateNix = {
          enable = true;

          determinateNixd = {
            builder.state = "enabled";
            garbageCollector.strategy = "automatic";
          };

          customSettings.trusted-users = [ username ];
        };
      }
      (lib.mkIf cfg.distributedBuilds.enable {
        determinateNix = {
          distributedBuilds = true;
          customSettings.builders-use-substitutes = true;
          buildMachines = cfg.distributedBuilds.machines;
        };
      })
    ]
  );
}
