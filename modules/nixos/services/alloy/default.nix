{
  config,
  lib,
  ...
}:
let
  cfg = config.wthueb.services.alloy;
  sharedConfig = builtins.readFile ./config.alloy;
in
{
  options.wthueb.services.alloy = {
    enable = lib.mkEnableOption "Grafana Alloy log collection";

    lokiUrl = lib.mkOption {
      type = lib.types.str;
      description = "Loki HTTP push endpoint used by Alloy.";
    };

    user = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Static account to run Alloy as, or null to use the upstream service default.";
    };

    extraGroups = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Supplementary groups for the static Alloy account.";
    };

    extraConfig = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = ''
        Alloy configuration appended after the shared journal collection and
        log normalization pipeline. Additional log sources should normally
        forward to `loki.process.strip_ansi.receiver`.
      '';
      example = lib.literalExpression ''
        builtins.readFile ./docker.alloy
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    services.alloy = {
      enable = true;
      extraFlags = [ "--server.http.listen-addr=0.0.0.0:12345" ];
    };

    systemd.services.alloy.serviceConfig.User = lib.mkIf (cfg.user != null) cfg.user;
    users.users = lib.mkIf (cfg.user != null) {
      ${cfg.user} = {
        isSystemUser = true;
        group = cfg.user;
        inherit (cfg) extraGroups;
      };
    };
    users.groups = lib.mkIf (cfg.user != null) { ${cfg.user} = { }; };

    wthueb.exporters.scrapeTargets = [
      {
        job = "alloy";
        port = 12345;
      }
    ];

    environment.etc."alloy/config.alloy".text = ''
      ${sharedConfig}

      loki.write "default" {
        endpoint {
          url = ${builtins.toJSON cfg.lokiUrl}
        }
        external_labels = {
          host_name = constants.hostname,
        }
      }

      ${cfg.extraConfig}
    '';
  };
}
