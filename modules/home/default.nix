{ inputs, ... }:
{
  imports = [
    inputs.sops-nix.homeManagerModules.sops
    ./programs/bash.nix
    ./programs/brave.nix
    ./programs/direnv.nix
    ./programs/filebot.nix
    ./programs/keyboardcleantool.nix
    ./programs/neomutt.nix
    ./programs/neovim.nix
    ./programs/nushell.nix
    ./programs/sketchybar
    ./programs/wezterm.nix
    ./security/tcc.nix
    ./services/bartender.nix
    ./services/bettermouse.nix
    ./services/macshot.nix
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
