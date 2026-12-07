{
  config,
  lib,
  username,
  ...
}:
let
  home = config.home-manager.users.${username};
  cfg = home.wthueb.programs.sketchybar;
  bar = home.programs.sketchybar;
  keyboard = home.wthueb.keyboard;
  desktop = config.wthueb.desktop;
  bundledConfig = desktop.enable && cfg.enable && bar.enable;
  bundledService = desktop.enable && cfg.managedServiceEnabled;
  yabaiEnabled = config.wthueb.services.yabai.enable;
  yabai = bundledService && yabaiEnabled;
  skhd =
    bundledService && keyboard.enable && keyboard.yabaiBindings && home.wthueb.services.skhd.enable;
  amphetamine = bundledService && config.wthueb.programs.amphetamine.installed;
  sketchybar = lib.getExe bar.package;
in
{
  options.wthueb.desktop.barHeight = lib.mkOption {
    type = lib.types.ints.positive;
    default = 32;
    description = "Default SketchyBar height in pixels for the Darwin desktop profile.";
  };

  config.wthueb.services.yabai = {
    externalBarHeight = lib.mkIf (cfg.managedServiceEnabled && yabaiEnabled) cfg.height;
    signals = lib.mkIf yabai ''
      yabai -m signal --add event=window_focused action="${sketchybar} --trigger window_focus"
      yabai -m signal --add event=window_title_changed active=yes action="${sketchybar} --trigger title_change"
    '';
  };

  config.home-manager.users.${username}.config = lib.mkMerge [
    {
      targets.darwin.defaults.NSGlobalDomain._HIHideMenuBar = cfg.managedServiceEnabled;
    }
    (lib.mkIf desktop.enable {
      wthueb.programs.sketchybar = {
        enable = true;
        height = desktop.barHeight;
      };
    })
    (lib.mkIf bundledConfig {
      programs.sketchybar = {
        configType = "lua";
        config = {
          source = ./config;
          recursive = true;
        };
        extraPackages = lib.optional yabai config.services.yabai.package;
      };

      wthueb.keyboard.skhdModeCommand = lib.mkIf skhd (
        label: "${sketchybar} --set skhd_status label=${lib.escapeShellArg label}"
      );

      xdg.configFile."sketchybar/bar_config.lua".text = ''
        return {
            height = ${toString cfg.height},
            integrations = {
                yabai = ${lib.boolToString yabai},
                skhd = ${lib.boolToString skhd},
                amphetamine = ${lib.boolToString amphetamine},
            },
        }
      '';
    })
  ];
}
