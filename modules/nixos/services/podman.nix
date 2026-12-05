{
  config,
  lib,
  utils,
  ...
}:
let
  cfg = config.wthueb.services.podman;
  autoUpdateLogFormat = ''level=info msg="Container auto-update result" unit={{printf "%q" .Unit}} container={{printf "%q" .ContainerName}} image={{printf "%q" .Image}} policy={{printf "%q" .Policy}} updated={{printf "%q" .Updated}}'';
in
{
  options.wthueb.services.podman = {
    enable = lib.mkEnableOption "Podman with automatic pruning";
    autoUpdate.enable = lib.mkEnableOption "frequent Podman registry auto-updates with structured logs";
  };

  config = lib.mkIf cfg.enable {
    virtualisation.podman = {
      enable = true;
      autoPrune.enable = true;
    };

    systemd = lib.mkIf cfg.autoUpdate.enable {
      timers.podman-auto-update = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = [
            ""
            "*-*-* *:00/15:00"
          ];
          RandomizedDelaySec = 0;
          AccuracySec = "1s";
        };
      };
      services.podman-auto-update.serviceConfig.ExecStart = [
        ""
        (utils.escapeSystemdExecArgs [
          (lib.getExe config.virtualisation.podman.package)
          "auto-update"
          "--format"
          autoUpdateLogFormat
        ])
      ];
    };
  };
}
