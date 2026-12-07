{
  config,
  pkgs,
  lib,
  username,
  ...
}:
let
  cfg = config.wthueb.desktop;
in
{
  imports = [
    ./options.nix
    ./sketchybar
  ];

  options.wthueb.desktop.elgato = lib.mkEnableOption "Elgato applications";

  config = lib.mkMerge [
    {
      home-manager.users.${username}.wthueb.desktop = {
        inherit (cfg) enable personal;
      };
    }
    (lib.mkIf cfg.enable (
      lib.mkMerge [
        {
          wthueb.programs = {
            amphetamine.enable = true;
            keyboardcleantool.enable = true;
            wezterm.muxServer.enable = true;
          };
          wthueb.services = {
            mouseless.enable = true;
            yabai.enable = true;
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
              "Home Assistant" = 1099568401;
              "WhatsApp Messenger" = 310633997;
            };
            casks = [
              "lyn"
              "private-internet-access"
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
