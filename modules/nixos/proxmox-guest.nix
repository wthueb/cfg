{
  inputs,
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:
let
  cfg = config.wthueb.proxmox-guest;
in
{
  imports = [
    inputs.disko.nixosModules.disko
    inputs.i915-sriov.nixosModules.default
  ];

  options.wthueb.proxmox-guest = {
    enable = lib.mkEnableOption "Proxmox guest integration";
    i915-sriov = lib.mkEnableOption "Intel i915 SR-IOV graphics support";

    swapSize = lib.mkOption {
      type = lib.types.ints.positive;
      default = 8 * 1024;
      description = "Size of /swapfile in MiB.";
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      (import (modulesPath + "/profiles/qemu-guest.nix") { })
      {
        boot.loader.systemd-boot = {
          enable = true;
          configurationLimit = 10;
        };

        boot.initrd.availableKernelModules = [
          "uhci_hcd"
          "ehci_pci"
          "ahci"
          "virtio_pci"
          "virtio_scsi"
          "sd_mod"
          "sr_mod"
        ];

        hardware.cpu.intel.updateMicrocode = true;

        swapDevices = [
          {
            device = "/swapfile";
            size = cfg.swapSize;
          }
        ];

        disko.devices.disk.main = {
          device = "/dev/sda";
          type = "disk";
          content = {
            type = "gpt";
            partitions = {
              ESP = {
                type = "EF00";
                size = "500M";
                content = {
                  type = "filesystem";
                  format = "vfat";
                  mountpoint = "/boot";
                  mountOptions = [ "umask=0077" ];
                };
              };
              root = {
                size = "100%";
                content = {
                  type = "filesystem";
                  format = "ext4";
                  mountpoint = "/";
                };
              };
            };
          };
        };

        boot.growPartition = true;
        fileSystems."/".autoResize = true;

        networking.useDHCP = lib.mkDefault true;

        nixpkgs.hostPlatform = "x86_64-linux";

        services.qemuGuest.enable = true;
        wthueb.services.tailscale.enable = true;
      }
      (lib.mkIf cfg.i915-sriov {
        boot.extraModulePackages = [ pkgs.i915-sriov ];

        hardware.graphics = {
          enable = true;
          extraPackages = with pkgs; [
            intel-media-driver
            intel-compute-runtime
            vpl-gpu-rt
          ];
        };
      })
    ]
  );
}
