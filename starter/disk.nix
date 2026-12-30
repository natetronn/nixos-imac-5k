# The partitions, found by the labels given to them in docs/install.md. macOS and Apple's own EFI partition aren't
# listed: NixOS doesn't touch them.
let
  subvolume = name: {
    device = "/dev/disk/by-label/NixOS";
    fsType = "btrfs";
    options = [ "subvol=${name}" "noatime" "compress=zstd:1" ];
  };
in
{
  fileSystems."/" = subvolume "@";
  fileSystems."/home" = subvolume "@home";
  fileSystems."/nix" = subvolume "@nix";
  fileSystems."/var/log" = subvolume "@log" // { neededForBoot = true; };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/NIXBOOT";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };

  # Swap: compressed memory first, then a file on the disk, made at the first boot. The size is in MB. Helps most on
  # an iMac with 8 GB.
  zramSwap = { enable = true; priority = 100; };
  swapDevices = [{ device = "/swapfile"; size = 8192; priority = 10; }];
}
