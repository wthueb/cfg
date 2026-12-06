{
  config,
  pkgs,
  username,
  ...
}:
{
  imports = [ ./alloy.nix ];

  wthueb.proxmox-guest = {
    enable = true;
    i915-sriov = true;
    swapSize = 32 * 1024;
  };

  boot.kernelModules = [ "ip_tables" ];

  wthueb.plex = {
    enable = true;
    openFirewall = true;
  };
  wthueb.services.tailscale.enable = true;

  wthueb.nas.shares.data.path = "/volume1/data";

  networking.firewall.allowedTCPPorts = [
    80
    443
  ];

  environment.systemPackages = [ pkgs.mailutils ];

  wthueb.video.enable = true;

  wthueb.services.docker = {
    enable = true;
    users = [ username ];
    metricsPort = 9323;
    cadvisor.enable = true;
  };

  services.postfix = {
    enable = true;
    settings.main.myhostname = config.networking.hostName;
  };

  wthueb.exporters = {
    scrapeTargets = [
      {
        job = "autobrr";
        port = 9074;
      }
      {
        job = "qui";
        port = 9075;
      }
    ];
    extraProcessNames = [
      {
        name = "sabnzbd";
        comm = [ "python3" ];
        cmdline = [ "SABnzbd.py" ];
      }
      {
        name = "bazarr";
        comm = [ "python3" ];
        cmdline = [ "bazarr" ];
      }
    ];
  };

  wthueb.services.ddclient = {
    enable = true;
    secretsFile = ./secrets-ddclient.yaml;
    zones = [
      "wi1.xyz"
      "willsplex.com"
      "willsjellyfin.com"
    ];
  };

  services.atd.enable = true;

  system.stateVersion = "24.11";
}
