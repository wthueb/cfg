{
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  plexMount = config.wthueb.nas.shares.plex.mountPoint;
  plexLibraries = [
    "movies"
    "movies4k"
    "shows"
    "shows4k"
  ];
  textfileDirectory = config.wthueb.exporters.textfileDirectory;
in
{
  imports = [
    ./alloy.nix
    ./wastebin.nix
  ];

  wthueb.proxmox-guest = {
    enable = true;
    i915-sriov = true;
    swapSize = 32 * 1024;
  };

  wthueb.plex = {
    enable = true;
    openFirewall = true;
  };
  wthueb.services.tailscale.enable = true;

  users.users.${username}.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMp7CCqNduBSgT6UoiEZJ4mU91jndbPVyLvpcBTCqjjC wil-mac nix remote builder"
  ];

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

  systemd.services.plex-media-usage = {
    description = "Measure Plex library disk usage for node exporter";
    unitConfig = {
      RequiresMountsFor = [ plexMount ];
      AssertPathIsMountPoint = plexMount;
    };
    path = [ pkgs.coreutils ];
    serviceConfig = {
      Type = "oneshot";
      TimeoutStartSec = "30min";
      SupplementaryGroups = [ "plex" ];
      ProtectSystem = "strict";
      ReadWritePaths = [ textfileDirectory ];
    };
    script = ''
      usage=$(du --summarize --block-size=1 --one-file-system -- ${
        lib.escapeShellArgs (map (library: "${plexMount}/${library}") plexLibraries)
      })
      tmpfile=$(mktemp ${lib.escapeShellArg "${textfileDirectory}/.plex-media-usage.XXXXXX"})
      trap 'rm -f -- "$tmpfile"' EXIT
      {
        printf '%s\n' '# HELP plex_media_disk_used_bytes Allocated disk bytes in the Plex media libraries on the NAS.'
        printf '%s\n' '# TYPE plex_media_disk_used_bytes gauge'
        while IFS=$'\t' read -r bytes directory; do
          printf 'plex_media_disk_used_bytes{library="%s"} %s\n' "''${directory##*/}" "$bytes"
        done <<< "$usage"
      } > "$tmpfile"
      chmod 0644 "$tmpfile"
      mv -T -- "$tmpfile" ${lib.escapeShellArg "${textfileDirectory}/plex-media-usage.prom"}
    '';
  };

  systemd.timers.plex-media-usage = {
    description = "Measure Plex library disk usage every six hours";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "*-*-* 04/6:15:00 UTC";
      Persistent = true;
    };
  };

  services.atd.enable = true;

  system.stateVersion = "24.11";
}
