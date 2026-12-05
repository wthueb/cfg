{
  config,
  lib,
  username,
  ...
}:
let
  cfg = config.wthueb.gc;
in
{
  imports = [ ./options.nix ];

  home-manager.users.${username}.wthueb.gc = {
    enable = lib.mkDefault cfg.enable;
    store.automatic = lib.mkDefault cfg.store.automatic;
    generations = {
      enable = lib.mkDefault cfg.generations.enable;
      olderThan = lib.mkDefault cfg.generations.olderThan;
    };
  };
}
