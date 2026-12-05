{ config, lib, ... }:
let
  cfg = config.wthueb.services.tailscale;
  tailscale = config.services.tailscale;
  exporters = config.wthueb.exporters;
in
{
  imports = [ ./options.nix ];

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      services.tailscale = {
        enable = true;
        useRoutingFeatures = "server";
      };

      networking.firewall = {
        trustedInterfaces = [ tailscale.interfaceName ];
        allowedUDPPorts = [ tailscale.port ];
      };

      services.openssh.extraConfig = lib.mkAfter ''
        Match Address 100.64.0.0/10
          PasswordAuthentication yes
      '';
    })
    (lib.mkIf (tailscale.enable && exporters.enable) {
      systemd.services.tailscale-metrics = {
        description = "Write Tailscale client metrics for node-exporter";
        after = [ "tailscaled.service" ];
        requires = [ "tailscaled.service" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${lib.getExe tailscale.package} metrics write ${exporters.textfileDirectory}/tailscale.prom";
          TimeoutStartSec = "10s";
          UMask = "0022";
        };
      };

      systemd.timers.tailscale-metrics = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnBootSec = "30s";
          OnUnitActiveSec = "30s";
          AccuracySec = "1s";
        };
      };
    })
  ];
}
