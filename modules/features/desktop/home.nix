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

        wthueb.programs.wezterm.enable = true;
      }
      (lib.mkIf pkgs.stdenv.isDarwin {
        wthueb.services = {
          raycast.enable = pkgs.stdenv.isDarwin;
          thaw.enable = pkgs.stdenv.isDarwin;
        };

        wthueb.programs.keyboardcleantool.enable = true;
        home.packages = [ pkgs.iina ];
      })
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
