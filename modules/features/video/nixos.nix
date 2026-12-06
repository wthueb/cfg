{
  config,
  username,
  ...
}:
{
  imports = [ ./options.nix ];

  home-manager.users.${username}.wthueb.video.enable = config.wthueb.video.enable;
}
