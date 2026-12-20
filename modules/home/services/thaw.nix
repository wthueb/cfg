{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.wthueb.services.thaw;
  app = "${cfg.package}/Applications/Thaw.app";
  logPath = "${config.home.homeDirectory}/Library/Logs/thaw.log";
in
{
  options.wthueb.services.thaw = {
    enable = lib.mkEnableOption "Thaw menu bar manager";

    package = lib.mkPackageOption pkgs "thaw" { };
  };

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !cfg.enable || pkgs.stdenv.hostPlatform.isDarwin;
          message = "wthueb.services.thaw is only supported on macOS";
        }
      ];
    }
    (lib.mkIf (cfg.enable && pkgs.stdenv.hostPlatform.isDarwin) {
      home.packages = [ cfg.package ];

      launchd.agents.thaw = {
        enable = true;
        config = {
          Program = "${app}/Contents/MacOS/Thaw";
          LimitLoadToSessionType = "Aqua";
          RunAtLoad = true;
          KeepAlive = true;
          StandardOutPath = logPath;
          StandardErrorPath = logPath;
        };
      };

      wthueb.security.tcc.permissions =
        let
          thaw = {
            client = app;
            bundleIdentifier = "com.stonerl.Thaw";
          };
        in
        {
          accessibility = [ thaw ];
          screenCapture = [ thaw ];
        };
    })
  ];
}
