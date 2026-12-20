{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.wthueb.services.raycast;
  app = "${cfg.package}/Applications/Raycast.app";
  logPath = "${config.home.homeDirectory}/Library/Logs/raycast.log";
in
{
  options.wthueb.services.raycast = {
    enable = lib.mkEnableOption "Your shortcut to everything";

    package = lib.mkPackageOption pkgs "raycast" { };
  };

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !cfg.enable || pkgs.stdenv.hostPlatform.isDarwin;
          message = "wthueb.services.raycast is only supported on macOS";
        }
      ];
    }
    (lib.mkIf (cfg.enable && pkgs.stdenv.hostPlatform.isDarwin) {
      home.packages = [ cfg.package ];

      wthueb.security.tcc.permissions =
        let
          raycast = {
            client = app;
            bundleIdentifier = "com.raycast.macos";
          };
        in
        {
          accessibility = [ raycast ];
          calendar = [ raycast ];
        };

      targets.darwin.defaults."com.raycast.macos".DisableAutomaticUpdates = true;

      launchd.agents.raycast = {
        enable = true;
        config = {
          Program = "${app}/Contents/MacOS/Raycast";
          LimitLoadToSessionType = "Aqua";
          RunAtLoad = true;
          KeepAlive.SuccessfulExit = false;
          StandardOutPath = logPath;
          StandardErrorPath = logPath;
        };
      };
    })
  ];
}
