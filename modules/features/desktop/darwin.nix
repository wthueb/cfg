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
  imports = [ ./options.nix ];

  options.wthueb.desktop = {
    elgato = lib.mkEnableOption "Elgato applications";
    sketchybar.height = lib.mkOption {
      type = lib.types.nullOr lib.types.ints.positive;
      default = null;
      description = "Host override for the SketchyBar height in pixels. Null uses the Home Manager setting.";
    };
  };

  config = lib.mkMerge [
    {
      home-manager.users.${username}.wthueb = {
        desktop = {
          enable = lib.mkDefault cfg.enable;
          personal = lib.mkDefault cfg.personal;
        };
        programs.sketchybar.height = lib.mkIf (cfg.sketchybar.height != null) cfg.sketchybar.height;
      };
    }
    (lib.mkIf cfg.enable (
      lib.mkMerge [
        {
          wthueb.programs = {
            amphetamine.enable = true;
            keyboardcleantool.enable = true;
            wezterm.muxServer.enable = lib.mkDefault true;
          };
          wthueb.services = {
            mouseless.enable = true;
            yabai.enable = lib.mkDefault true;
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
