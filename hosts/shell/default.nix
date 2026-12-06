{
  imports = [
    ./authelia.nix
    ./files.nix
    ./traefik-tracing.nix
    ./traefik.nix
  ];

  wthueb.proxmox-guest.enable = true;

  system.stateVersion = "26.05";
}
