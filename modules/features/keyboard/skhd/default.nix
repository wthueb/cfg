{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.keyboard;
  skhd = config.wthueb.services.skhd;
  sketchybar = config.wthueb.programs.sketchybar;
  weztermEnabled = config.programs.wezterm.enable;
  sketchybarStatus =
    skhd.enable
    && cfg.yabaiBindings
    && sketchybar.managedServiceEnabled
    && sketchybar.integrations.skhd;
  statusCommand =
    label:
    lib.optionalString sketchybarStatus " : sketchybar --set skhd_status label=${lib.escapeShellArg label}";
in
{
  options.wthueb.keyboard.yabaiBindings = lib.mkEnableOption "skhd shortcuts for Yabai";

  config = lib.mkIf (cfg.enable && pkgs.stdenv.isDarwin) {
    wthueb.programs.sketchybar.activeIntegrations.skhd = sketchybarStatus;
    wthueb.services.skhd = {
      enable = lib.mkDefault true;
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
            (lib.optionalString weztermEnabled "alt - return : wezterm")
          ]
          (
            builtins.readFile ./skhdrc + lib.optionalString cfg.yabaiBindings (builtins.readFile ./yabai.skhdrc)
          );
      extraPackages =
        lib.optionals cfg.yabaiBindings [
          pkgs.yabai
          pkgs.jq
        ]
        ++ lib.optional weztermEnabled config.programs.wezterm.package
        ++ lib.optional sketchybarStatus config.programs.sketchybar.package;
    };
  };
}
