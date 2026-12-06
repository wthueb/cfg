{ config, lib, ... }:
let
  cfg = config.wthueb.services.ddclient;
in
{
  options.wthueb.services.ddclient = {
    enable = lib.mkEnableOption "ddclient with SOPS-backed Cloudflare updates";
    secretsFile = lib.mkOption {
      type = lib.types.path;
      description = "SOPS file containing the Cloudflare token for ddclient.";
    };
    zones = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      description = "Cloudflare zones whose apex record ddclient updates.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.ddclient = {
      enable = true;
      interval = "1min";
      configFile = config.sops.templates."ddclient.conf".path;
    };

    users.users.ddclient = {
      isSystemUser = true;
      group = "ddclient";
    };
    users.groups.ddclient = { };

    sops.secrets.ddclient-cloudflare-token = {
      key = "cloudflare-token";
      sopsFile = cfg.secretsFile;
    };
    sops.templates."ddclient.conf".content = ''
      cache=/var/lib/ddclient/ddclient.cache
      foreground=yes
      quiet=no
      verbose=yes

      ssl=yes

      use=web, web=https://api.ipify.org

    ''
    + lib.concatStringsSep "\n" (
      map (zone: ''
        protocol=cloudflare
        ttl=1
        password=${config.sops.placeholder.ddclient-cloudflare-token}
        zone=${zone}
        ${zone}
      '') cfg.zones
    );
  };
}
