{
  config,
  pkgs,
  ...
}:
let
  domain = "share.wi1.xyz";
  autheliaUrl = "https://auth.wi1.xyz";
in
{
  wthueb.proxmox-guest.enable = true;

  services.zipline = {
    enable = true;
    settings = {
      CORE_HOSTNAME = "0.0.0.0";
      CORE_DEFAULT_DOMAIN = domain;
      CORE_RETURN_HTTPS_URLS = "true";
      CORE_TRUST_PROXY = "true";
      CORE_TRUSTED_PROXIES = "100.64.0.0/10,192.168.1.0/24";
      CORE_SECRET_FILE = "/var/lib/zipline/core-secret";
      FEATURES_OAUTH_REGISTRATION = "true";
      FEATURES_VERSION_CHECKING = "false";
      OAUTH_OIDC_CLIENT_ID = "zipline";
      OAUTH_OIDC_CLIENT_SECRET_FILE = "/run/credentials/zipline.service/oidc-client-secret";
      OAUTH_OIDC_AUTHORIZE_URL = "${autheliaUrl}/api/oidc/authorization";
      OAUTH_OIDC_TOKEN_URL = "${autheliaUrl}/api/oidc/token";
      OAUTH_OIDC_USERINFO_URL = "${autheliaUrl}/api/oidc/userinfo";
      OAUTH_OIDC_REDIRECT_URI = "https://${domain}/api/auth/oauth/oidc";
    };
  };

  sops.secrets.zipline-oidc-client-secret = {
    owner = "root";
    mode = "0400";
    restartUnits = [ "zipline.service" ];
  };

  systemd.services.zipline = {
    serviceConfig.LoadCredential = [
      "oidc-client-secret:${config.sops.secrets.zipline-oidc-client-secret.path}"
    ];
    path = [ pkgs.openssl ];
    preStart = ''
      if [ ! -s "$CORE_SECRET_FILE" ]; then
        secret=$(mktemp "$CORE_SECRET_FILE.XXXXXX")
        openssl rand -hex 32 > "$secret"
        mv -f "$secret" "$CORE_SECRET_FILE"
      fi
    '';
  };

  networking.firewall.allowedTCPPorts = [ config.services.zipline.settings.CORE_PORT ];

  system.stateVersion = "26.05";
}
