{ config, ... }:
{
  services.tempo = {
    enable = true;

    settings = {
      auth_enabled = false;
      usage_report.reporting_enabled = false;
      server = {
        http_listen_address = "127.0.0.1";
        http_listen_port = 3200;
        grpc_listen_address = "127.0.0.1";
        grpc_listen_port = 9096;
      };
      distributor.receivers.otlp.protocols.grpc.endpoint = "0.0.0.0:4317";
      live_store = {
        max_block_duration = "5m";
        wal.path = "/var/lib/tempo/live-store/wal";
        shutdown_marker_dir = "/var/lib/tempo/live-store";
      };
      backend_scheduler.local_work_path = "/var/lib/tempo";
      backend_worker.compaction.block_retention = "720h";
      query_frontend.metrics = {
        max_duration = config.services.tempo.settings.backend_worker.compaction.block_retention;
        concurrent_jobs = 8;
      };
      storage.trace = {
        backend = "local";
        wal.path = "/var/lib/tempo/wal";
        local.path = "/var/lib/tempo/blocks";
      };
    };
  };

  wthueb.exporters.scrapeTargets = [
    {
      job = "tempo";
      host = "127.0.0.1";
      port = config.services.tempo.settings.server.http_listen_port;
    }
  ];
}
