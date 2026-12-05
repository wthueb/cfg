{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.services.docker;
in
{
  options.wthueb.services.docker = {
    enable = lib.mkEnableOption "Docker with Compose";
    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Users to add to the Docker group.";
    };
    metricsPort = lib.mkOption {
      type = lib.types.nullOr lib.types.port;
      default = null;
      description = "Port for Docker daemon metrics, or null to disable them.";
    };
    cadvisor.enable = lib.mkEnableOption "cAdvisor for Docker";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ pkgs.docker-compose ];

    virtualisation.docker = {
      enable = true;
      logDriver = "local";
      daemon.settings.metrics-addr = lib.mkIf (
        cfg.metricsPort != null
      ) "0.0.0.0:${toString cfg.metricsPort}";
    };

    users.users = lib.genAttrs cfg.users (_: {
      extraGroups = [ "docker" ];
    });

    wthueb.exporters = {
      cadvisor.enable = lib.mkIf cfg.cadvisor.enable true;
      scrapeTargets = lib.optional (cfg.metricsPort != null) {
        job = "docker";
        port = cfg.metricsPort;
      };
    };
  };
}
