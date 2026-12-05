{ config, lib, ... }:
let
  cfg = config.wthueb.services.grafana;
  inherit (cfg) traceEndpoint;
in
{
  options.wthueb.services.grafana = {
    enable = lib.mkEnableOption "Grafana with metrics integration";
    traceEndpoint = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "OTLP gRPC endpoint for this service's traces, or null to disable trace integration.";
    };
    secretsFile = lib.mkOption {
      type = lib.types.path;
      description = "SOPS file containing Grafana's OAuth, signing, and datasource secrets.";
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        services.grafana.enable = true;

        wthueb.exporters.scrapeTargets = [
          {
            job = "grafana";
            port = config.services.grafana.settings.server.http_port;
          }
        ];

        sops.secrets =
          lib.genAttrs
            [
              "grafana-client-secret"
              "grafana-secret-key"
              "influxdb-token"
            ]
            (_: {
              sopsFile = cfg.secretsFile;
              owner = config.systemd.services.grafana.serviceConfig.User;
              restartUnits = [ "grafana.service" ];
            });
      }
      (lib.mkIf (traceEndpoint != null) {
        services.grafana.settings = {
          "tracing.opentelemetry" = {
            custom_attributes = "service.name:grafana,host.name:${config.networking.hostName}";
            sampler_type = "probabilistic";
            sampler_param = 1.0;
          };
          "tracing.opentelemetry.otlp" = {
            address = traceEndpoint;
            propagation = "w3c";
            insecure = true;
          };
        };
      })
    ]
  );
}
