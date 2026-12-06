{ config, lib, ... }:
let
  cfg = config.wthueb.services.authelia;
  instance = config.services.authelia.instances.main;
  secretPath = name: config.sops.secrets."authelia/${name}".path;
  metricsPort = 9959;
  secretNames = [
    "jwt-secret"
    "session-secret"
    "storage-encryption-key"
    "smtp-password"
    "oidc-hmac-secret"
    "oidc-issuer-private-key"
  ];
  mkSecrets =
    sopsFile: names:
    lib.genAttrs (map (name: "authelia/${name}") names) (_: {
      inherit sopsFile;
      owner = instance.user;
      group = instance.group;
      mode = "0400";
      restartUnits = [ "authelia-main.service" ];
    });
in
{
  options.wthueb.services.authelia = {
    enable = lib.mkEnableOption "Authelia with Redis, metrics, and SOPS-backed OIDC clients";
    clients = lib.mkOption {
      type = lib.types.listOf lib.types.attrs;
      default = [ ];
      description = "OIDC client settings, excluding the client secrets.";
    };
    secretsFile = lib.mkOption {
      type = lib.types.path;
      description = "SOPS file containing Authelia service secrets.";
    };
    clientSecretsFile = lib.mkOption {
      type = lib.types.path;
      default = cfg.secretsFile;
      defaultText = lib.literalExpression "config.wthueb.services.authelia.secretsFile";
      description = "SOPS file containing Authelia OIDC client secrets.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.authelia.instances.main = {
      enable = true;
      secrets = {
        jwtSecretFile = secretPath "jwt-secret";
        sessionSecretFile = secretPath "session-secret";
        storageEncryptionKeyFile = secretPath "storage-encryption-key";
        oidcHmacSecretFile = secretPath "oidc-hmac-secret";
        oidcIssuerPrivateKeyFile = secretPath "oidc-issuer-private-key";
      };
      environmentVariables.AUTHELIA_NOTIFIER_SMTP_PASSWORD_FILE = secretPath "smtp-password";
      settingsFiles = [ config.sops.templates."authelia-clients.yml".path ];
      settings = {
        telemetry.metrics = {
          enabled = true;
          address = "tcp://0.0.0.0:${toString metricsPort}/metrics";
        };
        session = {
          redis = {
            host = config.services.redis.servers.authelia.bind;
            port = config.services.redis.servers.authelia.port;
          };
        };
      };
    };

    wthueb.exporters.scrapeTargets = [
      {
        job = "authelia";
        port = metricsPort;
      }
    ];

    services.prometheus.exporters.redis = {
      enable = true;
      extraFlags = [
        "--redis.addr=redis://${config.services.redis.servers.authelia.bind}:${toString config.services.redis.servers.authelia.port}"
      ];
    };

    services.redis.servers.authelia = {
      enable = true;
      bind = "127.0.0.1";
      port = 6379;
      save = [
        [
          60
          1
        ]
      ];
    };

    systemd.services.authelia-main = {
      requires = [ "redis-authelia.service" ];
      after = [ "redis-authelia.service" ];
    };

    sops.secrets =
      mkSecrets cfg.secretsFile secretNames
      // mkSecrets cfg.clientSecretsFile (map (client: "client-${client.client_id}") cfg.clients);

    sops.templates."authelia-clients.yml" = {
      content = builtins.toJSON {
        identity_providers.oidc.clients = map (
          client:
          client
          // {
            client_secret = config.sops.placeholder."authelia/client-${client.client_id}";
          }
        ) cfg.clients;
      };
      owner = instance.user;
      group = instance.group;
      mode = "0400";
      restartUnits = [ "authelia-main.service" ];
    };
  };
}
