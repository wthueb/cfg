{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.services.prometheus;
  inherit (cfg) traceEndpoint;
  prometheus = config.services.prometheus;
  removeNulls =
    value:
    if builtins.isAttrs value then
      lib.mapAttrs (_: removeNulls) (lib.filterAttrs (name: v: name != "_module" && v != null) value)
    else if builtins.isList value then
      map removeNulls value
    else
      value;
in
{
  options.wthueb.services.prometheus = {
    enable = lib.mkEnableOption "Prometheus with metrics integration";
    traceEndpoint = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "OTLP gRPC endpoint for this service's traces, or null to disable trace integration.";
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        services.prometheus.enable = true;

        services.prometheus.checkConfig = "syntax-only";

        wthueb.exporters.scrapeTargets = [
          {
            job = "prometheus";
            host = "127.0.0.1";
            port = config.services.prometheus.port;
          }
        ];
      }
      (lib.mkIf (traceEndpoint != null) {
        services.prometheus.configText = builtins.toJSON (removeNulls {
          global = prometheus.globalConfig;
          scrape_configs = prometheus.scrapeConfigs;
          remote_write = prometheus.remoteWrite;
          remote_read = prometheus.remoteRead;
          rule_files = lib.optionals (!prometheus.enableAgentMode) (
            prometheus.ruleFiles
            ++ lib.optional (prometheus.rules != [ ]) (
              pkgs.writeText "prometheus.rules" (lib.concatStringsSep "\n" prometheus.rules)
            )
          );
          alerting.alertmanagers = prometheus.alertmanagers;
          tracing = {
            endpoint = traceEndpoint;
            client_type = "grpc";
            sampling_fraction = 1.0;
            insecure = true;
          };
        });
      })
    ]
  );
}
