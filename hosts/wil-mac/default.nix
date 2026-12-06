{
  self,
  config,
  username,
  ...
}:
let
  hm = config.home-manager.users.${username};
  builder = hostName: maxJobs: speedFactor: {
    inherit hostName maxJobs speedFactor;
    systems = [ "x86_64-linux" ];
    supportedFeatures = [
      "nixos-test"
      "benchmark"
      "big-parallel"
      "kvm"
    ];
    protocol = "ssh-ng";
    sshUser = builtins.head (
      builtins.attrNames self.nixosConfigurations.${hostName}.config.home-manager.users
    );
    sshKey = "${hm.home.homeDirectory}/.ssh/id_ed25519";
  };
in
{
  home-manager.users.${username}.imports = [ ../../profiles/home/sketchybar ];

  wthueb = {
    desktop = {
      enable = true;
      sketchybar.height = 45;
    };
    gc.store.automatic = false;
    keyboard.enable = true;
    programs.determinate-nix.distributedBuilds = {
      enable = true;
      machines = [
        (builder "minecraft" 4 3)
        (builder "mbk" 4 1)
      ];
    };
    services = {
      codex-lb.enable = true;
      #meridian.enable = true;
      tailscale.enable = true;
    };
    video.enable = true;
  };

  homebrew = {
    brews = [ ];

    masApps = {
      "Xcode" = 497799835;
    };

    casks = [
      "dbeaver-enterprise" # not in nixpkgs
      "docker-desktop" # not in nixpkgs
      "gimp" # no aarch64-darwin
      "google-drive" # not in nixpkgs
      "sabnzbd" # no aarch64-darwin
    ];
  };

  system = {
    defaults.dock = {
      persistent-apps =
        let
          braveApps = "${hm.home.homeDirectory}/Applications/Brave Browser Apps.localized";
          hmApps = "${hm.home.homeDirectory}/${hm.targets.darwin.copyApps.directory}";
        in
        [
          "${hmApps}/Brave Browser.app"
          "${hmApps}/Thunderbird.app"
          "${hmApps}/Vesktop.app"
          "/System/Applications/Messages.app"
          "${braveApps}/Google Calendar.app"
          "${hmApps}/Spotify.app"
          "${hmApps}/WezTerm.app"
          "${hmApps}/Plezy.app"
        ];
      persistent-others = [ ];
    };

    # Set Git commit hash for darwin-version.
    configurationRevision = self.rev or self.dirtyRev or null;

    # Used for backwards compatibility, please read the changelog before changing.
    # $ darwin-rebuild changelog
    stateVersion = 6;
  };

  ids.gids.nixbld = 30000;

  security.sudo.extraConfig = ''
    ${username} ALL=(ALL) NOPASSWD: ALL
  '';
}
