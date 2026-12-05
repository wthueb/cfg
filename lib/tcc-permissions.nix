{ lib }:
let
  inherit (lib) mkOption types;

  indirectObjectType = types.submodule {
    options = {
      identifier = mkOption {
        type = types.str;
        description = "Bundle identifier of the Apple Events target.";
      };

      path = mkOption {
        type = types.str;
        description = "Path used to derive the Apple Events target's code requirement.";
      };
    };
  };

  permissionEntryType = types.submodule {
    options = {
      client = mkOption {
        type = types.str;
        description = "Executable or signed app bundle whose canonical path must resolve into /nix/store.";
      };

      bundleIdentifier = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Use this signed bundle identifier as the TCC client instead of the executable path.";
      };

      indirectObject = mkOption {
        type = types.nullOr indirectObjectType;
        default = null;
        description = "Required Apple Events target; invalid for other permissions.";
      };
    };
  };

  permissionValueType = types.coercedTo types.str (client: { inherit client; }) permissionEntryType;
in
mkOption {
  type = types.attrsOf (types.listOf permissionValueType);
  default = { };
  description = ''
    TCC permission entries grouped by service. Simple entries may be executable
    paths. Bundle grants must declare a bundleIdentifier, and Apple Events
    entries must also declare an indirectObject.
  '';
}
