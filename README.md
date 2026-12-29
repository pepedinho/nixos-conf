# Pepe's NixOS Configuration

NixOS 26.11 + Home Manager configuration for the `pepe` machine (dual boot with Windows), using Limine, automatic Secure Boot, Hyprland/UWSM, and Zsh.

## Repository structure

```text
flake.nix                 # NixOS + Home Manager flake (nixosConfigurations.pepe)
hosts/pepe/
  default.nix             # host configuration (user, network, locale, HM)
  hardware.nix            # Intel microcode, NVIDIA open, modesetting
  filesystems.nix         # / and /boot by label (nixos, NIXBOOT)
  limine.nix              # Limine + Secure Boot + Windows entry
  desktop.nix             # Hyprland/UWSM, greetd/tuigreet, PipeWire, desktop tools
home/pepe/
  default.nix             # Home Manager entry point
  zsh.nix                 # Zsh shell (OMZ, starship, zoxide, aliases)
  hyprland.nix            # Hyprland configuration in Lua + keybinds
  config/                 # raw config files (starship.toml, etc.)
modules/
  vars.nix                # shared variables (keyboardLayout = "fr")
```

## Expected disk layout

This guide assumes the NVMe disk `/dev/nvme0n1` is partitioned as follows:

| Partition | Usage | Action |
| --- | --- | --- |
| p1 | Windows ESP (GUID `4e22710c-bf65-4b0f-a4f3-4cb2e18df5c8`) | do not touch |
| p2 | Windows MSR | do not touch |
| p3 | Windows | do not touch |
| p4 | Windows Recovery | do not touch |
| p5 | FAT32, label `NIXBOOT`, mounted on `/boot` | **will be formatted** |
| p6 | ext4, label `nixos`, mounted on `/` | **will be formatted** |

The paths `/dev/disk/by-label/nixos` and `/dev/disk/by-label/NIXBOOT` are used by `filesystems.nix`: the labels must match exactly. If partition numbers differ, adapt the `mkfs` commands. If the Windows partition GUID changes, update the Windows entry in `hosts/pepe/limine.nix`.

## Prerequisites

- NixOS minimal ISO USB drive (x86_64) and network access during installation.
- Backup of important data.
- If Windows is encrypted with BitLocker, retrieve the BitLocker recovery key before changing Secure Boot settings (`manage-bde -status` from Windows): changing Secure Boot can trigger a recovery prompt.
- The whole installation must be done in UEFI mode.

## Installation

### 1. Prepare the BIOS for Secure Boot

The official NixOS ISO is not signed by Microsoft: Secure Boot must be disabled to boot from the USB drive. The machine must also be put into **Setup Mode** so that NixOS's personal keys can be enrolled:

1. In the BIOS/UEFI, disable **Secure Boot**.
2. In the Secure Boot / Key Management options, **delete or clear all keys** (PK, KEK, db). Depending on the BIOS: "Delete all Secure Boot variables", "Erase all Secure Boot variables", etc.
   - **Do not** use "Restore factory keys": that would reinstall the OEM keys and exit Setup Mode.
3. Save and reboot from the NixOS USB drive.

Before formatting, verify the partitions:

```bash
lsblk -f
```

Also verify that the machine is in Setup Mode:

```bash
bootctl status | grep -i 'Secure Boot'
```

or by reading the UEFI `SetupMode` variable (the last byte must be `1`):

```bash
od -An -t u1 /sys/firmware/efi/efivars/SetupMode-8be4df61-93ca-11d2-aa0d-00e098032b8c
```

### 2. Format and mount p5 and p6

> Warning: these commands erase the contents of p5 and p6.

```bash
sudo mkfs.fat -F 32 -n NIXBOOT /dev/nvme0n1p5
sudo mkfs.ext4 -L nixos /dev/nvme0n1p6

sudo mount /dev/disk/by-label/nixos /mnt
sudo mkdir -p /mnt/boot
sudo mount /dev/disk/by-label/NIXBOOT /mnt/boot
```

### 3. Copy the repository

From the USB drive or another source, copy the repository into Pepe's future home directory:

```bash
sudo mkdir -p /mnt/home/pepe/code
sudo cp -a /path/to/nix /mnt/home/pepe/code/nix
```

Replace `/path/to/nix` with the actual repository location (for example, the mount point of your USB drive).

### 4. Install NixOS

```bash
sudo nixos-install --flake /mnt/home/pepe/code/nix#pepe
```

While installing the bootloader, the output should include:

```text
auto generating keys
Enrolling keys to EFI variables...
Enrolled keys to the EFI variables!
...
signing limine...
```

At this point, the installer:

- generates the Secure Boot keys in `/var/lib/sbctl` on the target system;
- enrolls the keys together with Microsoft and firmware certificates (so Windows remains bootable);
- signs Limine and embeds the configuration hash;
- writes the kernel and initrd hashes into `limine.conf`.

If you see `Your system is not in Setup Mode` or an enrollment error, **do not re-enable Secure Boot**: check that the BIOS keys were actually cleared, put the machine back into Setup Mode, and run the installation again.

`nixos-install` prompts for a root password. Then set Pepe's user password (no password is stored in the repository):

```bash
sudo nixos-enter --root /mnt -c 'passwd pepe'
```

Set the repository ownership to the right user, then unmount and reboot:

```bash
sudo chown -R 1000:100 /mnt/home/pepe/code/nix
sudo umount -R /mnt
sudo reboot
```

### 5. First boot and re-enabling Secure Boot

Leave Secure Boot disabled for this first boot. In Limine, boot NixOS, log in as `pepe` (tuigreet then starts Hyprland), and check the key state:

```bash
sbctl status
sbctl verify
```

`sbctl status` should show that Setup Mode is disabled (the keys were enrolled successfully), and `sbctl verify` should show that Limine is signed (and that the Windows boot loader is signed by Microsoft).

Then reboot into the BIOS, **re-enable Secure Boot** while keeping the custom keys (do not restore factory keys), and test:

- Limine → NixOS
- Limine → Windows

Secure Boot stays enabled for both Windows and NixOS.

## Daily use

To apply a configuration change:

```bash
cd ~/code/nix
sudo nixos-rebuild switch --flake .#pepe
```

To prepare the next generation without rebooting immediately:

```bash
sudo nixos-rebuild boot --flake .#pepe
```

On every rebuild, the Limine installer updates `limine.conf`, recomputes and enrolls the configuration hash, and re-signs Limine with the local keys. **No BIOS action or `sbctl` command is needed.**

Important notes:

- Do not delete `/var/lib/sbctl`: it contains the machine's Secure Boot private keys. An encrypted backup outside the repository is recommended.
- Never commit `/var/lib/sbctl` or any password to git.
- The keyboard layout used by the system, the TTY, and Hyprland is changed in a single place: `modules/vars.nix` (`keyboardLayout`).

## Secure Boot troubleshooting

- **Check status**: `sbctl status` and `sbctl verify`.
- **Keys cleared in the BIOS or a BIOS update that reset the keys**:
  1. put the machine back into Setup Mode (Secure Boot disabled + BIOS keys cleared);
  2. if `/var/lib/sbctl/keys` still exists, enroll them: `sudo sbctl enroll-keys --microsoft --firmware-builtin`;
  3. run `sudo nixos-rebuild boot --flake .#pepe` to re-sign Limine and update the configuration;
  4. re-enable Secure Boot.
- **Complete loss of `/var/lib/sbctl`**: put the machine back into Setup Mode, delete `/var/lib/sbctl`, then run `sudo nixos-rebuild boot --flake .#pepe` so the Limine module generates and enrolls new keys. Re-enable Secure Boot afterwards.

## Checking from WSL (development)

```bash
nix eval .#nixosConfigurations.pepe.config.boot.loader.limine.secureBoot.enable
nix eval .#nixosConfigurations.pepe.config.boot.loader.limine.secureBoot.autoEnrollKeys.enable
nix eval --raw .#nixosConfigurations.pepe.config.system.build.toplevel.drvPath
```

The first two commands must print `true` (do not use `--raw` for booleans), and the third must print a `.drv` path without errors.
