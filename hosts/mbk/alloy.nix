{ lib, pkgs, ... }:
{
  wthueb.services.alloy = {
    extraConfig = builtins.readFile ./config.alloy;
    user = "alloy";
    extraGroups = [ "docker" ];
  };

  systemd.services.alloy-qbittorrent-log-access = {
    wantedBy = [ "multi-user.target" ];
    before = [ "alloy.service" ];
    unitConfig.ConditionPathExists = "/opt/docker/plex/qbittorrent/qBittorrent/data/logs/qbittorrent.log";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${lib.getExe' pkgs.acl "setfacl"} -m u:alloy:r-- /opt/docker/plex/qbittorrent/qBittorrent/data/logs/qbittorrent.log";
    };
  };
  systemd.paths.alloy-qbittorrent-log-access = {
    wantedBy = [ "multi-user.target" ];
    pathConfig.PathChanged = "/opt/docker/plex/qbittorrent/qBittorrent/data/logs";
  };
}
