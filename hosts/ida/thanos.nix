{ config, lib, ... }:
let
  bucketDirectory = "/var/lib/thanos-bucket";
  bucketAccess = {
    SupplementaryGroups = [ "thanos-bucket" ];
  };
  objstore.config = {
    type = "FILESYSTEM";
    config.directory = bucketDirectory;
  };
  loopback = "127.0.0.1";
  listen = port: "${loopback}:${toString port}";
  httpPorts = {
    sidecar = 10902;
    store = 10912;
    query = 10922;
    compact = 10932;
  };
  inherit (config.services) prometheus thanos;
in
{
  services.prometheus = {
    globalConfig.external_labels.prometheus = config.networking.hostName;
    extraFlags = [
      "--storage.tsdb.min-block-duration=2h"
      "--storage.tsdb.max-block-duration=2h"
    ];
  };

  services.thanos = {
    sidecar = {
      enable = true;
      inherit objstore;
      prometheus.url = "http://${listen prometheus.port}";
      http-address = listen httpPorts.sidecar;
      grpc-address = listen 10901;
    };
    store = {
      enable = true;
      inherit objstore;
      http-address = listen httpPorts.store;
      grpc-address = listen 10911;
    };
    query = {
      enable = true;
      http-address = listen httpPorts.query;
      grpc-address = listen 10921;
      endpoints = [
        thanos.sidecar.grpc-address
        thanos.store.grpc-address
      ];
      query.auto-downsampling = true;
    };
    compact = {
      enable = true;
      inherit objstore;
      http-address = listen httpPorts.compact;
      retention = {
        resolution-raw = "15d";
        resolution-5m = "90d";
        resolution-1h = "1y";
      };
    };
  };

  users.groups.thanos-bucket = { };
  systemd.tmpfiles.rules = [ "d ${bucketDirectory} 2770 root thanos-bucket -" ];
  systemd.services = {
    thanos-sidecar.serviceConfig = bucketAccess // {
      UMask = "0007";
    };
    thanos-store.serviceConfig = bucketAccess // {
      ReadOnlyPaths = [ bucketDirectory ];
    };
    thanos-compact.serviceConfig = bucketAccess // {
      ReadWritePaths = [ bucketDirectory ];
      UMask = "0007";
    };
  };

  wthueb.exporters.scrapeTargets = lib.mapAttrsToList (component: port: {
    job = "thanos-${component}";
    host = loopback;
    inherit port;
  }) httpPorts;
}
