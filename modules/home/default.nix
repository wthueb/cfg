{ inputs, ... }:
{
  imports = [
    inputs.sops-nix.homeManagerModules.sops
    ./darwin.nix
    ./direnv.nix
    ./programs/bash.nix
    ./programs/brave.nix
    ./programs/filebot.nix
    ./programs/neomutt.nix
    ./programs/neovim.nix
    ./programs/nushell.nix
    ./programs/sketchybar.nix
    ./programs/wezterm.nix
    ./services/bartender.nix
    ./services/bettermouse.nix
    ./services/raycast.nix
    ./services/skhd.nix
    ./services/ssh-agent.nix
    ./services/thaw.nix

    ../features/desktop/home.nix
    ../features/gc/home.nix
    ../features/keyboard/home.nix
    ../features/video/home.nix
  ];
}
