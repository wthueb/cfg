{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.programs.sketchybar;
  sketchybar = config.programs.sketchybar;
in
{
  options.wthueb.programs.sketchybar = {
    enable = lib.mkEnableOption "SketchyBar with its Lua configuration";
    height = lib.mkOption {
      type = lib.types.ints.positive;
      default = 32;
      description = "Bar height in pixels.";
    };
    managedServiceEnabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable && sketchybar.enable && sketchybar.service.enable;
      readOnly = true;
      internal = true;
    };
    integrations = lib.genAttrs [ "yabai" "skhd" "amphetamine" ] (
      name: lib.mkEnableOption "the SketchyBar integration with ${name}" // { internal = true; }
    );
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.nerd-fonts.sauce-code-pro ];

    xdg.configFile."sketchybar/bar_config.lua".text = ''
      return {
          height = ${toString cfg.height},
          integrations = {
              yabai = ${lib.boolToString cfg.integrations.yabai},
              skhd = ${lib.boolToString cfg.integrations.skhd},
              amphetamine = ${lib.boolToString cfg.integrations.amphetamine},
          },
      }
    '';

    programs.sketchybar = {
      enable = true;
      configType = "lua";
      config = {
        source = ./sketchybar/config;
        recursive = true;
      };
    };
  };
}
