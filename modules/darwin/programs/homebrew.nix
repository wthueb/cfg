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
      greedyCasks = true;
    };

    home-manager.users.${username}.home.sessionPath = [ "${config.homebrew.prefix}/bin" ];
  };
}
