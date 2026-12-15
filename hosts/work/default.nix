{
  self,
  lib,
  ...
}:
{
  wthueb = {
    appStore.enable = false;
    desktop = {
      enable = true;
      elgato = true;
      personal = false;
    };
    keyboard.enable = true;
    sipDisabled = false;
  };

  homebrew.brews = [ "sf" ];

  system = {
    configurationRevision = self.rev or self.dirtyRev or null;
    stateVersion = 6;
  };
}
