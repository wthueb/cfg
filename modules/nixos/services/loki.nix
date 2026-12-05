{ config, lib, ... }:
let
  cfg = config.wthueb.services.loki;
  inherit (cfg) traceEndpoint;
in
{
  options.wthueb.services.loki = {
    enable = lib.mkEnableOption "Loki with metrics integration";
    traceEndpoint = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "OTLP gRPC endpoint for this service's traces, or null to disable trace integration.";
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        services.loki.enable = true;

        wthueb.exporters.scrapeTargets = [
          {
            job = "loki";
            port = config.services.loki.configuration.server.http_listen_port;
          }
        ];
      }
      (lib.mkIf (traceEndpoint != null) {
        services.loki.configuration.tracing.enabled = true;

        systemd.services.loki.environment = {
          OTEL_TRACES_EXPORTER = "otlp";
          OTEL_EXPORTER_OTLP_ENDPOINT = "http://${traceEndpoint}";
          OTEL_EXPORTER_OTLP_PROTOCOL = "grpc";
          OTEL_PROPAGATORS = "tracecontext,baggage";
          OTEL_TRACES_SAMPLER = "parentbased_traceidratio";
          OTEL_TRACES_SAMPLER_ARG = "1.0";
        };
      })
    ]
  );
}
