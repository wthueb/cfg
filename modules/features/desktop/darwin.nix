{
  config,
  pkgs,
  lib,
  username,
  ...
}:
let
  cfg = config.wthueb.desktop;
  homeConfig = config.home-manager.users.${username};
in
{
  imports = [ ./options.nix ];

  options.wthueb.desktop.elgato = lib.mkEnableOption "Elgato applications";

  config = lib.mkMerge [
    {
      home-manager.users.${username}.wthueb.desktop = {
        enable = lib.mkDefault cfg.enable;
        personal = lib.mkDefault cfg.personal;
        sketchybar.height = lib.mkDefault cfg.sketchybar.height;
      };
    }
    (lib.mkIf cfg.enable (
      lib.mkMerge [
        {
          wthueb.programs = {
            amphetamine.enable = true;
            keyboardcleantool.enable = true;
            wezterm.enable = true;
          };
          wthueb.services = {
            mouseless.enable = true;
            yabai = {
              enable = true;
              extraPackages = [ pkgs.sketchybar ];
              signals = ''
                yabai -m signal --add event=window_focused action="sketchybar --trigger window_focus"
                yabai -m signal --add event=window_title_changed active=yes action="sketchybar --trigger title_change"
              '';
              externalBarHeight = lib.mkIf homeConfig.programs.sketchybar.enable homeConfig.wthueb.programs.sketchybar.height;
            };
          };

          environment.systemPackages = [ pkgs.iina ];

          homebrew.casks = [
            "cleanshot" # not in nixpkgs
            "macfuse" # not in nixpkgs
          ];
        }
        (lib.mkIf cfg.personal {
          homebrew = {
            masApps = {
              "Bitwarden" = 1352778147;
              "WhatsApp Messenger" = 310633997;
            };
            casks = [
              "lyn"
              "steam"
            ];
          };
        })
        (lib.mkIf cfg.elgato {
          homebrew.casks = [
            "elgato-stream-deck"
            "elgato-wave-link"
          ];
        })
      ]
    ))
  ];
}
