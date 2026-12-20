{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.programs.brave;
  brave = {
    client = "${pkgs.brave}/Applications/Brave Browser.app";
    bundleIdentifier = "com.brave.Browser";
  };
in
{
  options.wthueb.programs.brave.enable =
    lib.mkEnableOption "Brave with Darwin app permission declarations";

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.brave ];
    wthueb.security.tcc.permissions = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      camera = [ brave ];
      microphone = [ brave ];
      webBrowserPublicKeyCredential = [ brave ];
    };
  };
}
