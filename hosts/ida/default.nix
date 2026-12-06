{
  imports = [
    ./exporters
    ./grafana
    ./influxdb.nix
    ./loki.nix
    ./prometheus.nix
    ./scrape-jobs.nix
    ./tempo.nix
    ./tracing.nix
  ];

  wthueb.proxmox-guest.enable = true;

  system.stateVersion = "25.05";
}
