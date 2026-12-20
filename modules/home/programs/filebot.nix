{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.wthueb.programs.filebot.enable = lib.mkEnableOption "FileBot with its license file";

  config = lib.mkIf config.wthueb.programs.filebot.enable {
    home.packages = lib.optional pkgs.stdenv.hostPlatform.isLinux pkgs.filebot;

    xdg.dataFile."filebot/data/.license".source =
      config.lib.file.mkOutOfStoreSymlink config.sops.secrets.filebot.path;

    sops.secrets.filebot = {
      sopsFile = ../../../secrets/filebot.psm;
      format = "binary";
    };
  };
}
