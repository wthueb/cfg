{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.video;
in
{
  imports = [ ./options.nix ];

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      ffmpeg-full
      imagemagick
      mediainfo
      yt-dlp
    ];

    wthueb.programs.filebot.enable = true;
  };
}
