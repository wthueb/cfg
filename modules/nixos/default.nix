{
  imports = [
    ./exporters.nix
    ./nas.nix
    ./plex.nix
    ./programs/determinate-nix.nix
    ./programs/wezterm.nix
    ./proxmox-guest.nix
    ./services/alloy
    ./services/authelia.nix
    ./services/ddclient.nix
    ./services/docker.nix
    ./services/grafana.nix
    ./services/loki.nix
    ./services/mktxp.nix
    ./services/openssh.nix
    ./services/podman.nix
    ./services/prometheus.nix
    ./services/traefik.nix

    ../features/gc/nixos.nix
    ../features/tailscale/nixos.nix
    ../features/video/nixos.nix
  ];
}
