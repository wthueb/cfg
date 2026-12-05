{
  imports = [
    ./hardware.nix
    ./prometheus.nix
    ./scrape-jobs.nix
    ./exporters
    ./grafana
    ./loki.nix
    ./tempo.nix
    ./tracing.nix
    ./influxdb.nix
  ];

  wthueb.services.tailscale.enable = true;

  system.stateVersion = "25.05";
}
