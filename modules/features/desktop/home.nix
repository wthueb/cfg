{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.desktop;
in
{
  imports = [ ./options.nix ];

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        home.packages = with pkgs; [
          nerd-fonts.fira-code
          nerd-fonts.sauce-code-pro
          nil
          nixfmt
          postman
          spotify
        ];

        fonts.fontconfig.enable = true;

        wthueb.programs = {
          sketchybar = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
            enable = true;
            height = lib.mkDefault cfg.sketchybar.height;
          };
          wezterm.enable = true;
        };

        wthueb.services = {
          raycast.enable = pkgs.stdenv.isDarwin;
          thaw.enable = pkgs.stdenv.isDarwin;
        };
      }
      (lib.mkIf cfg.personal {
        home.packages =
          (with pkgs; [
            element-desktop
            (if stdenv.hostPlatform.isDarwin then firefox-bin-unwrapped else firefox-bin)
            thunderbird-esr-bin
            vesktop
            winbox
          ])
          ++ lib.optional pkgs.stdenv.hostPlatform.isDarwin pkgs.plezy;

        wthueb.programs.brave.enable = true;
      })
    ]
  );
}
