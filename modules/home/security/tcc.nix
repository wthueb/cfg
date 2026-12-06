{ lib, ... }:
{
  options.wthueb.security.tcc.permissions =
    (import ../../../lib/tcc-permissions.nix { inherit lib; })
    // {
      internal = true;
    };
}
