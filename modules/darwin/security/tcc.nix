{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.security.tcc;

  serviceSpecs = {
    accessibility = {
      scope = "system";
      service = "kTCCServiceAccessibility";
      authReason = 4;
      flags = 0;
      indirectType = 0;
    };
    inputMonitoring = {
      scope = "system";
      service = "kTCCServiceListenEvent";
      authReason = 4;
      flags = 0;
      indirectType = 0;
    };
    contacts = {
      scope = "user";
      service = "kTCCServiceAddressBook";
      authReason = 2;
      flags = 0;
      indirectType = null;
    };
    photos = {
      scope = "user";
      service = "kTCCServicePhotos";
      authReason = 2;
      flags = 16;
      indirectType = null;
    };
    microphone = {
      scope = "user";
      service = "kTCCServiceMicrophone";
      authReason = 2;
      flags = 0;
      indirectType = null;
    };
    screenCapture = {
      scope = "system";
      service = "kTCCServiceScreenCapture";
      authReason = 4;
      flags = 0;
      indirectType = 0;
    };
    camera = {
      scope = "user";
      service = "kTCCServiceCamera";
      authReason = 2;
      flags = 0;
      indirectType = null;
    };
    bluetooth = {
      scope = "user";
      service = "kTCCServiceBluetoothAlways";
      authReason = 2;
      flags = 0;
      indirectType = null;
    };
    calendar = {
      scope = "user";
      service = "kTCCServiceCalendar";
      authReason = 2;
      flags = 16;
      indirectType = null;
    };
    webBrowserPublicKeyCredential = {
      scope = "user";
      service = "kTCCServiceWebBrowserPublicKeyCredential";
      authReason = 2;
      flags = 0;
      indirectType = null;
    };
    appleEvents = {
      scope = "user";
      service = "kTCCServiceAppleEvents";
      authReason = 3;
      flags = null;
      indirectType = 0;
    };
  };

  permissionNames = builtins.attrNames cfg.permissions;
  unknownPermissionNames = builtins.filter (
    name: !(builtins.hasAttr name serviceSpecs)
  ) permissionNames;

  knownPermissions = lib.filterAttrs (name: _: builtins.hasAttr name serviceSpecs) cfg.permissions;
  expandedEntries = lib.concatLists (
    lib.mapAttrsToList (
      name: entries:
      map (
        entry:
        serviceSpecs.${name}
        // {
          inherit (entry) client bundleIdentifier indirectObject;
        }
      ) entries
    ) knownPermissions
  );

  appleEventsValid = builtins.all (entry: entry.indirectObject != null) (
    cfg.permissions.appleEvents or [ ]
  );
  otherIndirectObjectsAbsent =
    builtins.all (name: builtins.all (entry: entry.indirectObject == null) cfg.permissions.${name})
      (
        builtins.filter (name: name != "appleEvents" && builtins.hasAttr name serviceSpecs) permissionNames
      );

  primaryUser = config.system.primaryUser;
  homePermissions =
    if primaryUser == null then
      { }
    else
      config.home-manager.users.${primaryUser}.wthueb.security.tcc.permissions or { };

  manifest = pkgs.writeText "nix-tcc-manifest.json" (builtins.toJSON expandedEntries);
  manager = pkgs.writeShellApplication {
    name = "nix-tcc-manager";
    runtimeInputs = [
      pkgs.gnugrep
      pkgs.gnused
      pkgs.jq
      pkgs.sqlite
      pkgs.uutils-coreutils-noprefix
    ];
    text = builtins.readFile ./tcc-manager.sh;
  };

  systemDatabase = "/Library/Application Support/com.apple.TCC/TCC.db";
  managerArguments = lib.escapeShellArgs [
    "--manifest"
    manifest
    "--system-db"
    systemDatabase
    "--user"
    primaryUser
  ];
in
{
  options.wthueb.security.tcc = {
    enable = lib.mkEnableOption "declarative TCC permissions for Nix store executables and app bundles";

    permissions = import ../../../lib/tcc-permissions.nix { inherit lib; };
  };

  config = lib.mkMerge [
    {
      wthueb.security.tcc = {
        enable = lib.mkDefault (cfg.permissions != { });
        permissions = homePermissions;
      };

      assertions = [
        {
          assertion = !cfg.enable || primaryUser != null;
          message = "wthueb.security.tcc.enable requires system.primaryUser to be set";
        }
        {
          assertion = unknownPermissionNames == [ ];
          message = "unsupported wthueb.security.tcc permission(s): ${lib.concatStringsSep ", " unknownPermissionNames}";
        }
        {
          assertion = appleEventsValid;
          message = "every wthueb.security.tcc.permissions.appleEvents entry requires indirectObject";
        }
        {
          assertion = otherIndirectObjectsAbsent;
          message = "indirectObject is only valid for wthueb.security.tcc.permissions.appleEvents";
        }
      ];

      system.build = {
        tccManager = manager;
        tccManifest = manifest;
      };
    }
    (lib.mkIf cfg.enable {
      system.activationScripts.checks.text = lib.mkAfter ''
        ${manager}/bin/nix-tcc-manager check ${managerArguments}
      '';

      system.activationScripts.extraActivation.text = lib.mkAfter ''
        (
          liveRoots=$(mktemp "''${TMPDIR:-/tmp}/nix-tcc-live-roots.XXXXXX")
          trap 'rm -f -- "$liveRoots"' EXIT
          if ! nixStore=$(command -v nix-store); then
            echo "error: wthueb.security.tcc could not find nix-store in the activation PATH" >&2
            exit 1
          fi
          "$nixStore" -qR "$systemConfig" >"$liveRoots"
          ${manager}/bin/nix-tcc-manager apply ${managerArguments} --live-roots "$liveRoots"
        )
      '';
    })
  ];
}
