{ self, ... }:
{
  wthueb = {
    desktop = {
      enable = true;
      personal = false;
    };
    keyboard.enable = true;
  };

  system = {
    configurationRevision = self.rev or self.dirtyRev or null;
    stateVersion = 6;
  };
}
