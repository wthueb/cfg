{ config, lib, ... }:
let
  cfg = config.wthueb.services.traefik;
  metricsPort = cfg.metrics.port;
in
{
  options.wthueb.services.traefik = {
    enable = lib.mkEnableOption "Traefik with optional Prometheus metrics";
    cloudflareAcme = {
      enable = lib.mkEnableOption "SOPS-backed Cloudflare ACME credentials";
      secretsFile = lib.mkOption {
        type = lib.types.path;
        description = "SOPS file containing the Cloudflare token and ACME email for Traefik.";
      };
    };
    metrics.port = lib.mkOption {
      type = lib.types.nullOr (lib.types.ints.between 1 65535);
      default = null;
      description = ''
        TCP port for a dedicated Prometheus entry point, or null to disable it.
        This module does not open the port in the firewall.
      '';
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      { services.traefik.enable = true; }

      (lib.mkIf (metricsPort != null) {
        services.traefik.staticConfigOptions = {
          entryPoints.metrics.address = ":${toString metricsPort}";
          metrics.prometheus.entryPoint = "metrics";
        };

        wthueb.exporters.scrapeTargets = [
          {
            job = "traefik";
            port = metricsPort;
            scrapeInterval = "5s";
          }
        ];
      })

      (lib.mkIf cfg.cloudflareAcme.enable {
        services.traefik.environmentFiles = [ config.sops.templates."traefik.env".path ];

        sops.secrets = {
          cloudflare-token.sopsFile = cfg.cloudflareAcme.secretsFile;
          acme-email.sopsFile = cfg.cloudflareAcme.secretsFile;
        };

        sops.templates."traefik.env" = {
          content = ''
            CF_DNS_API_TOKEN=${config.sops.placeholder.cloudflare-token}
            ACME_EMAIL=${config.sops.placeholder.acme-email}
          '';
          owner = config.systemd.services.traefik.serviceConfig.User;
          group = config.systemd.services.traefik.serviceConfig.Group;
          mode = "0400";
          restartUnits = [ "traefik.service" ];
        };
      })
    ]
  );
}
