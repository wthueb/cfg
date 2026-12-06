{
  self,
  lib,
  username,
  ...
}:
{
  home-manager.users.${username}.imports = [ ../../profiles/home/sketchybar ];

  wthueb = {
    appStore.enable = false;
    desktop = {
      enable = true;
      elgato = true;
      personal = false;
    };
    keyboard.enable = true;
    security.tcc.enable = lib.mkForce false;
  };

  homebrew.brews = [ "sf" ];

  system = {
    configurationRevision = self.rev or self.dirtyRev or null;
    stateVersion = 6;
  };
}
