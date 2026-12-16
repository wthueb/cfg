{
  config,
  username,
  ...
}:
let
  cfg = config.wthueb.video;
in
{
  imports = [ ./options.nix ];

  home-manager.users.${username}.wthueb.video.enable = cfg.enable;
}
