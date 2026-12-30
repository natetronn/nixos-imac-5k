# Install

These steps erase the `LINUX` partition made in [Before you start](before-you-start.md) and leave macOS alone. Read a step before
typing it, the partitioning one twice.

## 1. Start the installer

Plug in the USB stick and turn the iMac on while holding **Option**. Choose the orange **EFI Boot**. If there are two, try the one
furthest to the right first.

If the screen goes dark and stays dark, turn the iMac off and on and try again: the Radeon Pro 5300 sometimes fails to start with
the installer's kernel. The installed system has a fix.

At the prompt, become root for the rest of the steps:

```sh
sudo -i
```

## 2. Get online

With a cable there is nothing to do. For Wi-Fi, load Apple's firmware from the macOS on the disk first, then connect:

```sh
mkdir -p /lib/firmware/brcm
get-apple-firmware        # choose: retrieve the firmware directly from macOS
nmtui                     # Activate a connection
```

If Wi-Fi doesn't show up, see [t2linux's Wi-Fi steps for NixOS](https://wiki.t2linux.org/distributions/nixos/installation/#wi-fi-and-bluetooth-setup).

Check it: `ping -c 3 github.com`

**Easier from another computer:** set a password with `passwd nixos`, find the address with `ip -4 a`, and from the other computer
run `ssh nixos@ADDRESS`, then `sudo -i`. Now the commands can be pasted.

## 3. Partition

Look at what is there:

```sh
sgdisk -p /dev/nvme0n1
```

Expect three partitions: **1**, 300 MB, Apple's EFI. **2**, macOS. **3**, `LINUX`, the size you chose. **If yours looks different,
stop**, and change the numbers below to match.

This deletes partition 3 and makes two in its place: 4 GB for the boot menu and kernels, the rest for NixOS.

```sh
sgdisk -d 3 \
  -n 3:0:+4G -t 3:ef00 -c 3:NIXBOOT \
  -n 4:0:0   -t 4:8300 -c 4:NixOS \
  /dev/nvme0n1
partprobe /dev/nvme0n1
sgdisk -p /dev/nvme0n1    # 1 and 2 as before, then NIXBOOT and NixOS
```

## 4. Format and mount

The labels matter: the config finds the partitions by them.

```sh
mkfs.vfat -F 32 -n NIXBOOT /dev/nvme0n1p3
mkfs.btrfs -f -L NixOS /dev/nvme0n1p4

mkdir -p /mnt
mount /dev/nvme0n1p4 /mnt
for s in @ @home @nix @log; do btrfs subvolume create /mnt/$s; done
umount /mnt

mount -o subvol=@,compress=zstd:1,noatime /dev/nvme0n1p4 /mnt
mkdir -p /mnt/{home,nix,var/log,boot}
mount -o subvol=@home,compress=zstd:1,noatime /dev/nvme0n1p4 /mnt/home
mount -o subvol=@nix,compress=zstd:1,noatime  /dev/nvme0n1p4 /mnt/nix
mount -o subvol=@log,compress=zstd:1,noatime  /dev/nvme0n1p4 /mnt/var/log
mount -o umask=0077 /dev/nvme0n1p3 /mnt/boot
findmnt -R /mnt
```

The disk isn't encrypted. If you want that, set it up here with LUKS, and change `disk.nix` to match.

## 5. Get the starter config

[Fork this repo](../README.md#fork-it-first) first, from any computer. In these commands, put your GitHub name in place of
`YOUR-NAME`:

```sh
mkdir -p /mnt/etc/nixos
cd /mnt/etc/nixos
nix flake init -t github:YOUR-NAME/nixos-imac-5k
nano flake.nix            # here too: YOUR-NAME, in the line nixos-imac-5k.url
nano configuration.nix
```

Change the lines marked `CHANGE`: your user name, time zone, language and keyboard layout. Leave
`imac5k.display.joinHalves = false` for now.

Then start from the versions this was tested with. The T2 cache has the kernel for them:

```sh
nix flake lock \
  --override-input nixpkgs github:NixOS/nixpkgs/23bf3288d87fd6d46b0f2ef6e7050b770839f5d6 \
  --override-input nixos-hardware github:NixOS/nixos-hardware/30df15cf202a5afb53eb10139ae6b8dc7ab2c920
```

This only decides where you begin. The [updates](make-it-yours.md#updates) after the install go on from there.

## 6. Install

First choose whether to download the T2 kernel or compile it: [with or without the cache](kernel-cache.md). With it is much quicker
and is what most people will want.

**With the cache:**

```sh
nixos-install --flake /mnt/etc/nixos#imac \
  --option extra-substituters https://cache.soopy.moe \
  --option extra-trusted-public-keys cache.soopy.moe-1:0RZVsQeR+GOh0VQI9rvnHz55nVXkFardDqfm4+afjPo=
```

If it starts compiling `linux-t2` anyway, see [Troubleshooting](troubleshooting.md#the-kernel-is-being-compiled).

**Without the cache:** set `imac5k.t2Cache = false;` in `configuration.nix`, then either
[build on another computer](kernel-cache.md#installing-without-the-cache) or let the iMac compile the kernel, which takes very long:

```sh
nixos-install --flake /mnt/etc/nixos#imac
```

Either way it also downloads a macOS recovery image from Apple, for the Wi-Fi firmware.

At the end it asks for a password for root. Then set one for yourself, with your user name instead of `me`:

```sh
nixos-enter --root /mnt -c 'passwd me'
reboot
```

Take the USB stick out.

Next: [First start](first-start.md)
