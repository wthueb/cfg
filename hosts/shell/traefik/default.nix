{
  self,
  config,
  lib,
  ...
}:
{
  imports = [ ./tracing.nix ];

  wthueb.services.traefik = {
    enable = true;
    cloudflareAcme = {
      enable = true;
      secretsFile = ./secrets.yaml;
    };
    metrics.port = 8082;
  };

  networking.firewall.allowedTCPPorts = [
    80
    443
    32400
  ];

  services.traefik =
    let
      theme = "catppuccin-mocha";
    in
    {
      staticConfigOptions = {
        global = {
          checkNewVersion = false;
          sendAnonymousUsage = false;
        };

        entryPoints = {
          traefik.address = ":8080";

          web = {
            address = ":80";
            asDefault = true;
            observability.traceVerbosity = "detailed";
          };

          websecure = {
            address = ":443";
            asDefault = true;
            observability.traceVerbosity = "detailed";
            http.tls = {
              certResolver = "acmeResolver";
              domains = [
                {
                  main = "wi1.xyz";
                  sans = [ "*.wi1.xyz" ];
                }
                {
                  main = "willsplex.com";
                  sans = [ "*.willsplex.com" ];
                }
                {
                  main = "willsjellyfin.com";
                  sans = [ "*.willsjellyfin.com" ];
                }
              ];
            };
          };

          plex = {
            address = ":32400";
            http.tls = { };
            observability.traceVerbosity = "detailed";
          };
        };

        log = {
          level = "DEBUG";
          format = "json";
        };

        accessLog = {
          format = "json";
          bufferingSize = 100;
        };

        api = {
          insecure = true;
          dashboard = true;
        };

        metrics.prometheus = {
          addEntryPointsLabels = true;
          addRoutersLabels = true;
          addServicesLabels = true;
        };

        tracing = {
          serviceName = "traefik";
          sampleRate = 1.0;
          resourceAttributes."host.name" = config.networking.hostName;
          capturedRequestHeaders = [
            "CF-Connecting-IP"
            "CF-Connecting-IPv6"
            "X-Forwarded-For"
            "CF-Ray"
            "CF-IPCountry"
          ];
          capturedResponseHeaders = [ ];
          safeQueryParams = [ ];
          otlp.grpc = {
            endpoint = "127.0.0.1:4317";
            insecure = true;
          };
        };

        ping.entryPoint = "traefik";

        certificatesResolvers.acmeResolver.acme = {
          email = "$ACME_EMAIL";
          storage = "${config.services.traefik.dataDir}/acme.json";
          dnsChallenge = {
            provider = "cloudflare";
            delayBeforeCheck = 0;
          };
        };

        experimental.plugins.themepark = {
          moduleName = "github.com/packruler/traefik-themepark";
          version = "v1.4.2";
        };
      };

      dynamicConfigOptions.http =
        let
          files = builtins.filter (path: lib.pathIsRegularFile path && lib.hasSuffix ".nix" (toString path)) (
            lib.filesystem.listFilesRecursive ./routes
          );
        in
        lib.mkMerge (
          (map (
            f:
            (import f {
              inherit
                self
                config
                lib
                theme
                ;
            })
          ) files)
          ++ [
            {
              middlewares = {
                add-trailing-slash.redirectRegex = {
                  regex = "^(https?://[^/]+/[a-z0-9_]+)$";
                  replacement = "\${1}/";
                  permanent = true;
                };
              };
            }
          ]
        );
    };
}
