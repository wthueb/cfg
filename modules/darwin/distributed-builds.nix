{
  self,
  config,
  lib,
  username,
  ...
}:
let
  cfg = config.wthueb.distributedBuilds;
  mkBuildMachine =
    {
      hostName,
      maxJobs,
      speedFactor,
    }:
    {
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
      sshKey = "${config.users.users.${username}.home}/.ssh/id_ed25519";
    };
in
{
  options.wthueb.distributedBuilds.enable = lib.mkEnableOption "distributed builds using remote Linux builders";

  config = lib.mkIf cfg.enable {
    determinateNix = {
      distributedBuilds = true;
      customSettings.builders-use-substitutes = true;
      buildMachines = [
        (mkBuildMachine {
          hostName = "minecraft";
          maxJobs = 4;
          speedFactor = 3;
        })
        (mkBuildMachine {
          hostName = "mbk";
          maxJobs = 4;
          speedFactor = 1;
        })
      ];
    };
  };
}
