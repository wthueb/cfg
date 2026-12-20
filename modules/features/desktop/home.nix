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
        wthueb.programs.wezterm.enable = true;

        home.packages = with pkgs; [
          nerd-fonts.fira-code
          nerd-fonts.sauce-code-pro
          nil
          nixfmt
          postman
          spotify
        ];

        fonts.fontconfig.enable = true;
      }
      (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        wthueb = {
          services = {
            raycast.enable = true;
            thaw.enable = true;
          };

          programs.keyboardcleantool.enable = true;
        };

        home.packages = [ pkgs.iina ];
      })
      (lib.mkIf cfg.personal {
        wthueb.programs.brave.enable = true;

        home.packages =
          (with pkgs; [
            element-desktop
            firefox-bin
            thunderbird-esr-bin
            vesktop
            winbox
          ])
          ++ lib.optional pkgs.stdenv.hostPlatform.isDarwin pkgs.plezy;
      })
    ]
  );
}
