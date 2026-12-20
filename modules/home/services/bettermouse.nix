{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.wthueb.services.bettermouse;
  app = "${cfg.package}/Applications/BetterMouse.app";
  logPath = "${config.home.homeDirectory}/Library/Logs/bettermouse.log";
in
{
  options.wthueb.services.bettermouse = {
    enable = lib.mkEnableOption "BetterMouse mouse customization";

    package = lib.mkPackageOption pkgs "bettermouse" { };
  };

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !cfg.enable || pkgs.stdenv.hostPlatform.isDarwin;
          message = "wthueb.services.bettermouse is only supported on macOS";
        }
      ];
    }
    (lib.mkIf (cfg.enable && pkgs.stdenv.hostPlatform.isDarwin) {
      home.packages = [ cfg.package ];

      wthueb.security.tcc.permissions =
        let
          betterMouse = {
            client = app;
            bundleIdentifier = "com.naotanhaocan.BetterMouse";
          };
        in
        {
          accessibility = [ betterMouse ];
          bluetooth = [ betterMouse ];
        };

      launchd.agents.bettermouse = {
        enable = true;
        config = {
          Program = "${app}/Contents/MacOS/BetterMouse";
          LimitLoadToSessionType = "Aqua";
          RunAtLoad = true;
          KeepAlive = true;
          StandardOutPath = logPath;
          StandardErrorPath = logPath;
        };
      };
    })
  ];
}
