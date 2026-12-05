{ lib, ... }:
{
  options.wthueb.services.tailscale.enable = lib.mkEnableOption "Tailscale networking";
}
