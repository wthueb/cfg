{ config, lib, ... }:
{
  options.wthueb.sipDisabled = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Whether System Integrity Protection is (partially) disabled on this machine.";
  };

  config = lib.mkIf (!config.wthueb.sipDisabled) {
    wthueb.security.tcc.enable = lib.mkForce false;
    wthueb.services.yabai.scriptingAddition = lib.mkForce false;
  };
}
