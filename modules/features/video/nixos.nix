{
  config,
  lib,
  username,
  ...
}:
{
  imports = [ ./options.nix ];

  home-manager.users.${username}.wthueb.video.enable = lib.mkDefault config.wthueb.video.enable;
}
