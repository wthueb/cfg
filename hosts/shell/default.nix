{
  imports = [
    ./authelia.nix
    ./files.nix
    ./traefik-tracing.nix
    ./traefik.nix
  ];

  wthueb.proxmox-guest.enable = true;

  wthueb.services.ddclient = {
    enable = true;
    secretsFile = ./secrets-ddclient.yaml;
    zones = [
      "wi1.xyz"
      "willsplex.com"
      "willsjellyfin.com"
    ];
  };

  system.stateVersion = "26.05";
}
