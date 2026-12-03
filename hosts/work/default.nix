{
  self,
  lib,
  pkgs,
  username,
  ...
}:
{
  wthueb = {
    appStore.enable = false;
    desktop = {
      enable = true;
      elgato = true;
      personal = false;
      sketchybar.height = 32;
    };
    keyboard.enable = true;
    security.tcc.enable = lib.mkForce false;
  };

  home-manager.users.${username}.wthueb.services.thaw.package = pkgs.thaw2;

  system = {
    configurationRevision = self.rev or self.dirtyRev or null;
    stateVersion = 6;
  };
}
