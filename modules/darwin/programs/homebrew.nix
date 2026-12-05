{
  config,
  lib,
  username,
  ...
}:
{
  options.wthueb.programs.homebrew.enable =
    lib.mkEnableOption "Homebrew with activation and Home Manager PATH integration";

  config = lib.mkIf config.wthueb.programs.homebrew.enable {
    homebrew = {
      enable = true;
      onActivation = {
        autoUpdate = true;
        upgrade = true;
        cleanup = "zap"; # remove all formulae not listed
      };
    };

    home-manager.users.${username}.home = {
      sessionPath = lib.optional config.homebrew.enable (config.homebrew.prefix + "/bin");
    };
  };
}
