{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.programs.sketchybar;
  integrations = cfg.activeIntegrations;
in
{
  config = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
    lib.mkMerge [
      {
        wthueb.programs.sketchybar.enable = lib.mkIf config.wthueb.desktop.enable (lib.mkDefault true);
      }
      (lib.mkIf cfg.enable {
        home.packages = [ pkgs.nerd-fonts.sauce-code-pro ];

        wthueb.programs.sketchybar.integrations = {
          yabai = lib.mkDefault true;
          skhd = lib.mkDefault true;
          amphetamine = lib.mkDefault true;
        };

        xdg.configFile."sketchybar/bar_config.lua".text = ''
          return {
              height = ${toString cfg.height},
              integrations = {
                  yabai = ${lib.boolToString integrations.yabai},
                  skhd = ${lib.boolToString integrations.skhd},
                  amphetamine = ${lib.boolToString integrations.amphetamine},
              },
          }
        '';

        programs.sketchybar = {
          configType = "lua";
          config = {
            source = ./config;
            recursive = true;
          };
        };
      })
    ]
  );
}
