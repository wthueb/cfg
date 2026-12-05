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
      ]
      ++ lib.optionals cfg.personal [
        brave
        element-desktop
        firefox-bin
        plezy
        thunderbird-esr-bin
        vesktop
        winbox
      ];

    wthueb.security.tcc.permissions = lib.mkIf (cfg.personal && pkgs.stdenv.isDarwin) (
      let
        brave = {
          client = "${pkgs.brave}/Applications/Brave Browser.app";
          bundleIdentifier = "com.brave.Browser";
        };
      in
      {
        camera = [ brave ];
        microphone = [ brave ];
        webBrowserPublicKeyCredential = [ brave ];
      }
    );

    fonts.fontconfig.enable = true;

    programs.wezterm.enable = true;

    wthueb.services = {
      raycast.enable = pkgs.stdenv.isDarwin;
      thaw.enable = pkgs.stdenv.isDarwin;
    };
  };
}
