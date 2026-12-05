{ config, lib, ... }:
{
  options.wthueb.appStore.enable = lib.mkEnableOption "Mac App Store applications" // {
    default = true;
  };

  config.homebrew = {
    brews = lib.optional config.wthueb.appStore.enable "mas";
    masApps = lib.mkIf (!config.wthueb.appStore.enable) (lib.mkForce { });
  };
}
