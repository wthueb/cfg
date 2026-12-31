{
  self,
  lib,
  pkgs,
  username,
  ...
}:
{
  wthueb.programs.determinate-nix.enable = lib.mkForce false;
  determinateNix.enable = false;

  nix = {
    enable = true;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      trusted-users = [ username ];
    };
  };

  # curl 8.23.0 avoidance
  nix.settings.keep-derivations = false;
  system.replaceDependencies.replacements =
    assert lib.assertMsg (lib.versionOlder pkgs.curl.version "8.24.0")
      "Remove the curl graft: stable nixpkgs provides ${pkgs.curl.version}.";
    map (output: {
      oldDependency = pkgs.curl.${output};
      newDependency = pkgs.unstable.curl.${output};
    }) pkgs.curl.outputs;

  wthueb = {
    appStore.enable = false;
    desktop = {
      enable = true;
      elgato = true;
      webcam = true;
      personal = false;
    };
    keyboard.enable = true;
    sipDisabled = false;
  };

  home-manager.users.${username} = {
    home.packages = with pkgs; [ postgresql ];
    programs.awscli.enable = true;
  };

  homebrew.brews = [ "sf" ];

  system = {
    configurationRevision = self.rev or self.dirtyRev or null;
    stateVersion = 6;
  };
}
