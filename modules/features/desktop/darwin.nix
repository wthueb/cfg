{
  config,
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

  options.wthueb.desktop = {
    elgato = lib.mkEnableOption "Elgato applications";
    webcam = lib.mkEnableOption "Webcam applications";
  };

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
            wezterm.muxServer.enable = true;
          };
          wthueb.services = {
            mouseless.enable = true;
            yabai.enable = true;
          };

          homebrew.casks = [
            "macfuse" # not in nixpkgs
          ];
        }
        (lib.mkIf cfg.personal {
          homebrew = {
            masApps = {
              "Home Assistant" = 1099568401;
              "WhatsApp Messenger" = 310633997;
            };
            casks = [
              "1password"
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
        (lib.mkIf cfg.webcam {
          homebrew.casks = [ "insta360-link-controller" ];
        })
      ]
    ))
  ];
}
