{
  self,
  config,
  lib,
  ...
}:
let
  ida = self.nixosConfigurations.ida.config;
in
{
  wthueb.services.alloy = {
    enable = true;
    extraConfig = ''
      otelcol.receiver.otlp "traefik" {
        grpc {
          endpoint = ${builtins.toJSON config.services.traefik.staticConfigOptions.tracing.otlp.grpc.endpoint}
        }
        output {
          traces = [otelcol.processor.memory_limiter.traces.input]
        }
      }

      otelcol.processor.memory_limiter "traces" {
        check_interval = "1s"
        limit = "256MiB"
        output {
          traces = [otelcol.processor.batch.traces.input]
        }
      }

      otelcol.processor.batch "traces" {
        timeout = "5s"
        send_batch_size = 512
        send_batch_max_size = 1024
        output {
          traces = [otelcol.exporter.otlp.tempo.input]
        }
      }

      otelcol.exporter.otlp "tempo" {
        client {
          endpoint = "${ida.networking.hostName}:${lib.last (lib.splitString ":" ida.services.tempo.settings.distributor.receivers.otlp.protocols.grpc.endpoint)}"
          tls {
            insecure = true
          }
        }
      }
    '';
  };
}
