{ lib, ... }:
{
  options.wthueb.appStore.enable = lib.mkEnableOption "Mac App Store applications" // {
    default = true;
  };
}
