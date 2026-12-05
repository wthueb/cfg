{
  wthueb.services.prometheus.enable = true;
  services.prometheus = {
    globalConfig.scrape_interval = "10s";
    retentionTime = "90d";
  };
}
