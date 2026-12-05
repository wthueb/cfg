{
  config,
  lib,
  pkgs,
  ...
}:
let
  traceEndpoint = "127.0.0.1:14317";
in
{
  wthueb.services = {
    prometheus = { inherit traceEndpoint; };
    grafana = { inherit traceEndpoint; };
    loki = { inherit traceEndpoint; };
  };

  wthueb.services.alloy.extraConfig = ''
    otelcol.receiver.otlp "services" {
      grpc {
        endpoint = ${builtins.toJSON traceEndpoint}
      }
      output {
        traces = [otelcol.processor.memory_limiter.traces.input]
      }
    }

    otelcol.processor.memory_limiter "traces" {
      check_interval = "1s"
      limit = "256MiB"
      output {
        traces = [otelcol.processor.transform.traces.input]
      }
    }

    otelcol.processor.transform "traces" {
      trace_statements {
        context = "resource"
        statements = [
          `set(resource.attributes["host.name"], "${config.networking.hostName}")`,
          `set(resource.attributes["service.name"], "loki") where resource.attributes["service.name"] == "loki-all"`,
        ]
      }
      trace_statements {
        context = "span"
        statements = [
          `delete_key(span.attributes, "url.query")`,
          `replace_pattern(span.attributes["url.full"], "\\?.*$", "") where span.attributes["url.full"] != nil`,
          `replace_pattern(span.attributes["http.url"], "\\?.*$", "") where span.attributes["http.url"] != nil`,
          `replace_pattern(span.attributes["http.target"], "\\?.*$", "") where span.attributes["http.target"] != nil`,
        ]
      }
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
        endpoint = "127.0.0.1:${lib.last (lib.splitString ":" config.services.tempo.settings.distributor.receivers.otlp.protocols.grpc.endpoint)}"
        tls {
          insecure = true
        }
      }
    }
  '';
}
