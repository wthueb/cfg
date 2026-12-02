{ self, lib, ... }:
{
  wthueb = {
    appStore.enable = false;
    desktop = {
      enable = true;
      personal = false;
    };
    keyboard.enable = true;
    security.tcc.enable = lib.mkForce false;
  };

  system = {
    configurationRevision = self.rev or self.dirtyRev or null;
    stateVersion = 6;
  };
}
