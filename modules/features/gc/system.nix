{
  config,
  username,
  ...
}:
let
  cfg = config.wthueb.gc;
in
{
  imports = [ ./options.nix ];

  home-manager.users.${username}.wthueb.gc = {
    enable = cfg.enable;
    store.automatic = cfg.store.automatic;
    generations = {
      enable = cfg.generations.enable;
      olderThan = cfg.generations.olderThan;
    };
  };
}
