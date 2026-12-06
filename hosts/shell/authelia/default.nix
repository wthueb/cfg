{ lib, self, ... }:
let
  domain = "wi1.xyz";
  baseUrl = "https://${domain}";
  tailnet = "tiffany-vega.ts.net";
  clientFiles = builtins.filter (
    path: lib.pathIsRegularFile path && lib.hasSuffix ".nix" (toString path)
  ) (lib.filesystem.listFilesRecursive ./clients);
  clients = map (
    path:
    import path {
      inherit
        domain
        baseUrl
        tailnet
        self
        ;
    }
  ) clientFiles;
in
{
  wthueb.services.authelia = {
    enable = true;
    inherit clients;
    secretsFile = ./secrets.yaml;
    clientSecretsFile = ./clients/secrets.yaml;
  };

  services.authelia.instances.main.settings = {
    theme = "dark";
    default_2fa_method = "webauthn";
    server = {
      address = "tcp://127.0.0.1:9091/";
      disable_healthcheck = false;
      endpoints.authz.forward-auth.implementation = "ForwardAuth";
      headers.csp_template = "default-src 'self'; style-src 'self' 'nonce-\${NONCE}' 'sha256-47DEQpj8HBSa+/TImW+5JCeuQeRkm5NMpJWZG3hSuFU=' 'unsafe-inline' theme-park.dev raw.githubusercontent.com use.fontawesome.com; img-src 'self' theme-park.dev raw.githubusercontent.com data:; script-src 'self' 'nonce-\${NONCE}'; object-src 'none'; form-action 'self'; frame-ancestors 'self'; font-src use.fontawesome.com; base-uri 'self';";
    };
    log = {
      level = "debug";
      format = "json";
    };
    totp.disable = true;
    webauthn = {
      disable = false;
      enable_passkey_login = true;
      display_name = "Authelia";
    };
    duo_api.disable = true;
    identity_validation.reset_password = {
      jwt_lifespan = "5 minutes";
      jwt_algorithm = "HS256";
    };
    authentication_backend.file = {
      path = "/var/lib/authelia-main/users_database.yml";
      watch = true;
      search = {
        email = false;
        case_insensitive = false;
      };
      password = {
        algorithm = "argon2";
        argon2 = {
          variant = "argon2id";
          iterations = 3;
          memory = 65536;
          parallelism = 4;
          key_length = 32;
          salt_length = 16;
        };
      };
    };
    password_policy.zxcvbn = {
      enabled = true;
      min_score = 3;
    };
    privacy_policy.enabled = false;
    access_control = {
      default_policy = "one_factor";
      rules = [ ];
    };
    session = {
      name = "authelia_session";
      same_site = "lax";
      inactivity = "15m";
      expiration = "24h";
      remember_me = "6M";
      cookies = [
        {
          inherit domain;
          authelia_url = "https://auth.${domain}";
          default_redirection_url = baseUrl;
        }
      ];
    };
    regulation = {
      modes = [ "user" ];
      max_retries = 5;
      find_time = "2 minutes";
      ban_time = "5 minutes";
    };
    storage.local.path = "/var/lib/authelia-main/db.sqlite3";
    notifier = {
      disable_startup_check = false;
      smtp = {
        address = "smtp://mail.smtp2go.com:2525";
        timeout = "5 seconds";
        username = "auth.wi1.xyz";
        sender = "auth@wi1.xyz";
        subject = "[wi1.xyz] {title}";
      };
    };
    identity_providers.oidc = {
      enable_client_debug_messages = false;
      authorization_policies.policy_name = {
        default_policy = "one_factor";
        rules = [
          {
            policy = "deny";
            subject = "group:services";
            networks = [ "192.168.1.0/24" ];
          }
        ];
      };
      lifespans = {
        access_token = "1 hour";
        authorize_code = "1 minute";
        id_token = "1 hour";
        refresh_token = "90 minutes";
      };
      cors = {
        endpoints = [
          "authorization"
          "pushed-authorization-request"
          "token"
          "revocation"
          "introspection"
          "userinfo"
        ];
        allowed_origins = [ baseUrl ];
        allowed_origins_from_client_redirect_uris = false;
      };
      claims_policies.grafana.id_token = [
        "email"
        "name"
        "groups"
        "preferred_username"
      ];
    };
  };
}
