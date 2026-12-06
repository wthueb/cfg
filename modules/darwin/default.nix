{
  imports = [
    ./codex-lb.nix
    ./launchd-cleanup.nix
    ./meridian.nix
    ./programs/alerter.nix
    ./programs/amphetamine.nix
    ./programs/bash.nix
    ./programs/determinate-nix.nix
    ./programs/filebot.nix
    ./programs/homebrew.nix
    ./programs/keyboardcleantool.nix
    ./programs/sketchybar.nix
    ./programs/wezterm.nix
    ./security/tcc.nix
    ./services/kanata.nix
    ./services/mouseless.nix
    ./services/openssh.nix
    ./services/yabai.nix
    ./programs/app-store.nix

    ../features/desktop/darwin.nix
    ../features/gc/darwin.nix
    ../features/keyboard/darwin.nix
    ../features/tailscale/darwin.nix
    ../features/video/darwin.nix
  ];
}
