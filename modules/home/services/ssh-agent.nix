{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.services.ssh-agent;
  logPath = "${config.home.homeDirectory}/Library/Logs/ssh-agent.log";
in
{
  options.wthueb.services.ssh-agent = {
    enable = lib.mkEnableOption "the Home Manager SSH agent";
    logToFile = lib.mkEnableOption "logging the Darwin SSH agent to ~/Library/Logs";
  };

  config = lib.mkIf cfg.enable {
    services.ssh-agent.enable = true;
    launchd.agents.ssh-agent.config = lib.mkIf (pkgs.stdenv.hostPlatform.isDarwin && cfg.logToFile) {
      StandardOutPath = logPath;
      StandardErrorPath = logPath;
    };
  };
}
