{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.keyboard;
  skhd = config.wthueb.services.skhd;
  weztermApp = "${config.home.homeDirectory}/${config.targets.darwin.copyApps.directory}/WezTerm.app";
  statusCommand =
    label:
    let
      command = cfg.skhdModeCommand label;
    in
    lib.optionalString (command != "") " : ${command}";
in
{
  options.wthueb.keyboard = {
    yabaiBindings = lib.mkEnableOption "skhd shortcuts for Yabai";
    skhdModeCommand = lib.mkOption {
      type = lib.types.functionTo lib.types.str;
      default = _: "";
      description = "Command to run when entering a skhd mode, given the mode label (empty for the default mode).";
      internal = true;
    };
  };

  config = lib.mkIf (cfg.enable && pkgs.stdenv.hostPlatform.isDarwin) {
    wthueb.services.skhd = {
      enable = true;
      package = pkgs.skhd-zig;
      config =
        lib.replaceStrings
          [
            "skhd -k"
            "@profileDirectory@"
            "@defaultStatus@"
            "@modifyStatus@"
            "@resizeStatus@"
            "@weztermBinding@"
          ]
          [
            "${lib.getExe skhd.package} -k"
            config.home.profileDirectory
            (statusCommand "")
            (statusCommand "modify window")
            (statusCommand "resize window")
            (lib.optionalString config.programs.wezterm.enable "alt - return : /usr/bin/open -a ${lib.escapeShellArg weztermApp}")
          ]
          (
            builtins.readFile ./skhdrc + lib.optionalString cfg.yabaiBindings (builtins.readFile ./yabai.skhdrc)
          );
      extraPackages = lib.optionals cfg.yabaiBindings [
        pkgs.yabai
        pkgs.jq
      ];
    };
  };
}
