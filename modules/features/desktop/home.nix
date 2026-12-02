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
  imports = [ ./sketchybar ];

  config = lib.mkIf cfg.enable {
    home.packages =
      with pkgs;
      [
        nerd-fonts.fira-code
        nerd-fonts.sauce-code-pro
        nil
        nixfmt
        postman
        spotify
        thunderbird-esr-bin
      ]
      ++ lib.optionals cfg.personal [
        brave
        element-desktop
        firefox-bin
        plezy
        vesktop
        winbox
      ];

    fonts.fontconfig.enable = true;

    programs.wezterm.enable = true;

    wthueb.services = {
      raycast.enable = pkgs.stdenv.isDarwin;
      thaw.enable = pkgs.stdenv.isDarwin;
    };
  };
}
