{
  imports = [
    ./hardware.nix
    ./files.nix
    ./authelia.nix
    ./traefik.nix
    ./traefik-tracing.nix
  ];

  wthueb.services.tailscale.enable = true;

  system.stateVersion = "26.05";
}
