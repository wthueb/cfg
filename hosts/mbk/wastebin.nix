{ config, ... }:
{
  services.wastebin = {
    enable = true;
    settings = {
      WASTEBIN_ADDRESS_PORT = "127.0.0.1:8088";
      WASTEBIN_BASE_URL = "https://paste.wi1.xyz";
    };
    secretFile = config.sops.templates."wastebin.env".path;
  };

  sops.secrets = {
    wastebin-signing-key.sopsFile = ./secrets-wastebin.yaml;
    wastebin-password-salt.sopsFile = ./secrets-wastebin.yaml;
  };

  sops.templates."wastebin.env" = {
    mode = "0400";
    restartUnits = [ "wastebin.service" ];
    content = ''
      WASTEBIN_SIGNING_KEY=${config.sops.placeholder.wastebin-signing-key}
      WASTEBIN_PASSWORD_SALT=${config.sops.placeholder.wastebin-password-salt}
    '';
  };
}
