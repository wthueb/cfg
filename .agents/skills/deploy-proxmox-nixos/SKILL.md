---
name: deploy-proxmox-nixos
description: Provision a brand-new hosts/<name> NixOS configuration as a Proxmox VM on ms01-a or ms01-b. Run only on an explicit request to deploy that host, never for configuration changes, reviews, or planning alone.
disable-model-invocation: true
---

# Deploy a NixOS Proxmox guest

Invocation: `/skill:deploy-proxmox-nixos deploy <host> [cores, RAM, disk]`. An explicit request to deploy the named **new** host is required before changing anything. If the user only wants a plan or hasn't named the host, don't run the deployment. Don't use this for upgrades or reinstalls. Run from the repository root. Use Nix for missing local tools rather than installing them permanently.

## 1. Preflight and size the VM

- Resolve `<host>` to an exact directory under `hosts/` and to `nixosConfigurations.<host>`. Check the evaluated hostname, `x86_64-linux` platform, `wthueb.proxmox-guest.enable`, `disko.devices`, and bootloader. The shared guest module installs to `/dev/sda` on a SCSI disk, with GPT, a 500 MiB ESP, ext4 root, and a host-configured swapfile. Stop rather than guessing if the target or disk layout differs from what you can safely provision.
- Read the host module, its imports and runbook. Use actual configured workload requirements (e.g. JVM heap plus OS headroom, databases and retention, swapfile plus OS/data/growth, hardware or CPU requirements) and comparable guests' allocations to recommend vCPU cores, RAM (MiB/GiB), and main disk (GiB). Ask for **each missing** value in one message, with a suggestion and reason for each. Wait for answers; never silently accept suggestions. If supplied values cannot support the evaluated config, ask for revised values.
- Verify trusted Proxmox admin access, quorum, installer/installed guest SSH credentials, a working local Nix build path for `x86_64-linux` (an existing Nix builder is fine), and admin SOPS access. Review the Git status and ensure the intended host inputs are visible to the Git flake; don't accidentally omit untracked Nix or ciphertext files. Don't stage unrelated work, commit, or clobber existing edits. Identify the expected services, endpoints and any lifesign/heartbeat outputs for later verification.
- Query both nodes and the cluster, for example with `pvesh get /nodes/<node>/status`, `pvesh get /nodes/<node>/storage`, and `pvesh get /cluster/resources --type vm`. Check cluster-wide that the name isn't already used (including containers) and there isn't already a deployment of this host. Compare live CPU idle/load and assigned cores, available RAM, and available storage for images and ISO content. Check the bridge/VLAN and any hardware the host requires. Exclude nodes that can't satisfy the request with headroom. Choose the node with the most usable headroom for this VM: compare the smallest of CPU, RAM, and VM-storage headroom measured relative to the request, breaking a tie by free RAM, then free VM storage, then `ms01-a`. Record the figures and why the node won. Stop if either node's availability can't be determined or neither fits.

## 2. Reserve the LAN address and select the final VMID

Generate a MAC with the `BC:24:11` prefix and three random octets in Nushell:

```nushell
let suffix = (random binary 3 | encode hex | split chars | chunks 2 | each {|octet| $octet | str join } | str join ':')
let mac = $"BC:24:11:($suffix)"
$mac
```

Check the MAC case-insensitively against cluster-wide VM and container NIC configurations, including stopped guests. Generate another if it's already in use. Tell the user the hostname, MAC, and LAN/VLAN, and ask them to create a static DHCP reservation for that MAC and confirm the reserved LAN IPv4. **Do not create the VM until the user confirms the reservation and address.** Don't configure DHCP yourself. Tell the user to choose an available LAN IPv4 with a last octet of at least 100, because that octet will be the VMID.

Derive the final VMID from the confirmed LAN IPv4's last octet (e.g. `192.168.1.246` → `246`). Check cluster-wide availability with `pvesh get /cluster/nextid --vmid <id>` and check the target guest storage for orphan volumes at that ID. If the address is invalid for the intended LAN or the VMID is unsupported, occupied, or has leftover volumes, ask the user to update the reservation to a suitable address for the same MAC and confirm it before proceeding. Never evict another guest or overwrite its volumes.

## 3. Build, upload, and boot the installer

Build the ISO in the flake's `packages.x86_64-linux` set. The set itself isn't a derivation; select its `iso` member:

```nushell
nix build --no-link --print-out-paths .#packages.x86_64-linux.iso
```

Find the single ISO under the printed output's `iso/` directory. On the chosen node, select enabled ISO-capable storage and resolve the ISO volume/path with Proxmox (`pvesm status`, `pvesm path`). Copy the file to that node (e.g. `scp` to a temporary name on that storage, SHA-256 check, then rename to its final `.iso` name). Reuse an existing file only if its checksum matches; don't overwrite a different ISO. Confirm the final volume is visible in Proxmox.

Read the live `qm config` for `mbk`, `ida`, `shell`, `minecraft`, `transcoder`, and `zipline` on their current owning nodes (discover IDs and owners; don't assume them). Use the common effective settings for firmware/machine type, CPU model, sockets, memory/ballooning, SCSI controller, disk features, NIC model/bridge/VLAN, agent, and startup behavior. Expect OVMF, a fresh 4 MiB-type EFI vars disk with pre-enrolled keys off, `virtio-scsi-single`, a fresh `scsi0` on the node's guest storage (normally `local-zfs`, `backup=1,discard=on,iothread=1,ssd=1`), a VirtIO NIC, and the QEMU agent enabled. Verify against the live peers rather than copying one whole config. Don't inherit host-specific passthrough, disks, IDs, MACs, or other metadata; if a non-common setting is required by the new host, verify it fits the selected node and ask if the correct choice is unclear. Don't set tags, notes/description, or add ancillary pool, HA, or replication configuration as part of creating this guest.

Immediately before creation, recheck availability of the hostname, final VMID, target volumes, and reserved MAC. If the MAC has been taken, generate a new one and get the updated reservation confirmed before proceeding. Create a fresh VM at the final VMID with `qm create` using the exact hostname, approved sizing, and the reserved MAC explicitly set on `net0` (e.g. `--net0 virtio=<MAC>,bridge=<bridge>`, with the verified VLAN settings as applicable). Let Proxmox generate the other identities. Mount the ISO as a CD-ROM, put it first and `scsi0` second in the boot order, and verify the config, including the MAC, before starting the VM. Record the node, VMID, MAC, and reserved LAN IPv4.

Confirm the installer received the reserved LAN IPv4 through the DHCP lease for that MAC or the VM console (the ISO need not have an agent). If it doesn't match, stop and resolve the reservation before installing; don't proceed with an unexpected address. Verify the temporary installer's SSH host fingerprint against the VM console, not just the address. Connect to the installer ISO as `root` and confirm the live installer and expected blank install disk. After installation, use the login user from `mkSystem` (normally `wil`, with sudo; root SSH is disabled by default there).

## 4. Generate the host key and update recipients

Keep the fresh key outside the repo and Nix store. Use a private `mktemp -d` directory, with only the installed guest's files under it. For example, in Nushell:

```nushell
let tmp = (^mktemp -d | str trim)
let ssh_dir = ($tmp | path join etc ssh)
mkdir $ssh_dir
let key = ($ssh_dir | path join ssh_host_ed25519_key)
^ssh-keygen -q -t ed25519 -N '' -f $key
^chmod 600 $key
let public_key = $"($key).pub"
let recipient = (open --raw $public_key | ^nix run nixpkgs#ssh-to-age | str trim)
```

Check that the recipient is a valid `age1…` value. Retain the public key/fingerprint separately for post-install SSH verification, not the private key. Never print or read the private key or decrypted secrets into tool output. Once the directory exists, arrange cleanup on failure/abort as well as success (see step 7).

- In `.sops.yaml`, add `&server_<host>` for the new recipient. Add `*server_<host>` to the shared `^secrets/users\.yaml$` rule and add/update the host rule `^hosts/<host>/(.*/)?secrets(-\w+)?\.yaml$` with the admin and new host recipients. Use the repository's rule ordering and naming; escape any regex metacharacters. Preserve the admin, other hosts, and any other intended recipients. Review pre-existing host recipient entries rather than silently replacing an existing identity; stop if any guest is using it.
- Identify the affected encrypted files: `secrets/users.yaml`, existing host secrets matching its rule (including nested files), and any additional `sopsFile`/`defaultSopsFile` paths the host consumes whose rule needs this key. For cross-host secrets, first confirm that granting access to the entire file is intended. Use the first matching SOPS rule for each path; leave unrelated rules/files alone. From the repo root, run `sops updatekeys --yes <path>` (or `nix run nixpkgs#sops -- updatekeys --yes <path>`) for each affected file. Verify the recipient metadata and ciphertext-only diff. Don't boot an installed system built against stale recipient metadata.

## 5. Install from the local build

Immediately before running Disko, recheck that the reserved installer IPv4 belongs to the new VM/MAC and the evaluated Disko targets only that VM's intended blank disk(s). Set `$host`, `$target` (`root@LAN_IP` using the verified installer address) and `$tmp` (private extra-files directory from step 4). The installer writes the uploaded SSH key to `/mnt/etc/ssh/` before installing the system.

```nushell
nix run github:nix-community/nixos-anywhere/1.13.0 -- --flake $".#($host)" --target-host $target --build-on local --no-substitute-on-destination --phases disko,install --extra-files $tmp
```

Keep `--build-on local` even when using a configured Nix builder. Do not run kexec or the installer's reboot phase, and do not use `--copy-host-keys` to copy the live ISO's keys. If the command fails, diagnose before taking any next action; do not automatically rerun destructive Disko.

## 6. Eject, boot, and verify

After a successful install, eject/delete only the CD-ROM attachment in Proxmox (not the storage ISO), set the installed disk first in the boot order, and do a graceful shutdown/start so any pending hardware changes take effect. If the ISO doesn't support agent shutdown, use an orderly guest shutdown via installer SSH/console. Check `qm config` and `qm pending` for the disk boot order and absence of attached ISO media. Don't hard-reset a guest that is still writing.

- Reconfirm the NIC's LAN address and MAC match the reservation using the Proxmox guest agent and DHCP lease. SSH as the configured installed user, using a dedicated known-hosts file pinned to the generated **public** Ed25519 key; the ISO fingerprint is not the installed fingerprint. Verify hostname, system generation, `/` and `/boot` mounts and a working QEMU guest agent.
- Check `systemctl --failed` and the current boot logs/results for secret installation (`sops-install-secrets.service` / `sops-install-secrets-for-users.service` where applicable, and activation logs for any activation-script secrets). Verify configured secret paths exist with expected owners/modes using sudo without reading their contents; include the shared `neededForUsers` password secret. A reachable SSH port alone is not enough.
- Verify the units, timers, containers, health endpoints, and any lifesign messages expected from this host's own configuration/runbook. Check fresh logs/metrics or actual delivery as appropriate, using Grafana MCP (Loki, Prometheus, Tempo where applicable) to debug production issues. Don't claim verification from old messages, or send a fake lifesign. If a dependency, manual enrollment, or missing access prevents a check, report it and don't mark the deployment successful.

## 7. Clean up and report

After the installed guest's checks, delete the exact locally created `$tmp` recursively and confirm it's gone; retain only the public identity. Also clean up on failure or abort, without touching the guest's installed key. Report the last completed phase and remaining VM/SOPS changes on failure. If resuming, verify any already-installed identity against the recorded public key or agree a fresh-key recovery with the user; don't regenerate the key and silently invalidate recipients on a working guest.

Report the VMID, node, hostname, reserved LAN IPv4, MAC, and verification results.
