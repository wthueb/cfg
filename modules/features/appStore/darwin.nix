{ config, lib, ... }:
{
  homebrew = {
    brews = lib.optional config.wthueb.appStore.enable "mas";
    masApps = lib.mkIf (!config.wthueb.appStore.enable) (lib.mkForce { });
  };
}
