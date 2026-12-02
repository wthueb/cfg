{ lib, ... }:
{
  options.wthueb.tailscale.enable = lib.mkEnableOption "Tailscale networking";
}
