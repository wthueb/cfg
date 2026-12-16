{ config, lib, ... }:
let
  logPath = "${config.users.users.${config.system.primaryUser}.home}/Library/Logs/mouseless.log";
in
{
  options.wthueb.services.mouseless.enable =
    lib.mkEnableOption "Mouseless via Homebrew with a LaunchAgent";

  config = lib.mkIf config.wthueb.services.mouseless.enable {
    homebrew.casks = [ "mouseless" ];
    launchd.user.agents.mouseless.serviceConfig = {
      Program = "/Applications/Mouseless.app/Contents/MacOS/mouseless";
      LimitLoadToSessionType = "Aqua";
      RunAtLoad = true;
      KeepAlive = true;
      StandardOutPath = logPath;
      StandardErrorPath = logPath;
    };
  };
}
