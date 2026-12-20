{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.services.macshot;
  app = "${cfg.package}/Applications/macshot.app";
  logPath = "${config.home.homeDirectory}/Library/Logs/macshot.log";
in
{
  options.wthueb.services.macshot = {
    enable = lib.mkEnableOption "MacShot screenshot and recording tool";

    package = lib.mkPackageOption pkgs "macshot" { };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = pkgs.stdenv.hostPlatform.isDarwin;
        message = "wthueb.services.macshot is only supported on macOS";
      }
    ];

    home.packages = [ cfg.package ];

    launchd.agents.macshot = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      enable = true;
      config = {
        Program = "${app}/Contents/MacOS/macshot";
        LimitLoadToSessionType = "Aqua";
        RunAtLoad = true;
        KeepAlive.SuccessfulExit = false;
        StandardOutPath = logPath;
        StandardErrorPath = logPath;
      };
    };

    wthueb.security.tcc.permissions =
      let
        macshot = {
          client = app;
          bundleIdentifier = "com.sw33tlie.macshot.macshot";
        };
      in
      {
        camera = [ macshot ];
        screenCapture = [ macshot ];
      };
  };
}
