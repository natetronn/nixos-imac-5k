# The T2 chip: the kernel, the Wi-Fi and Bluetooth firmware, and the binary cache that has T2 kernels.
# The support itself comes from nixos-hardware's apple-t2 module.
{ config, lib, ... }:
{
  options.imac5k.t2Cache = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Download the T2 kernel from soopyc's cache (cache.soopy.moe) when it has the right version. Off: the kernel is
      compiled, and packages signed with that cache's key are not accepted. See docs/kernel-cache.md.
    '';
  };

  config = {
    # t2linux's newer kernel series. Its patches include 5K support for this iMac (7003) and the fix for the Radeon Pro
    # 5300 sometimes failing to start at boot (6001); the "stable" series has neither. (./kernel-7-3.nix has a newer one)
    hardware.apple-t2.kernelChannel = lib.mkDefault "latest";

    # Wi-Fi and Bluetooth firmware, taken from Apple's macOS recovery image, which is downloaded while building
    hardware.apple-t2.firmware.enable = lib.mkDefault true;
    hardware.enableRedistributableFirmware = lib.mkDefault true;

    # The cache with T2 kernels, run by soopyc, who also maintains the kernel package in nixos-hardware
    nix.settings = lib.mkIf config.imac5k.t2Cache {
      substituters = [ "https://cache.soopy.moe" ];
      trusted-public-keys = [ "cache.soopy.moe-1:0RZVsQeR+GOh0VQI9rvnHz55nVXkFardDqfm4+afjPo=" ];
    };

    # The T2 chip shows up as a USB network card (it has this address on every T2 Mac) with nothing behind it.
    # NetworkManager would wait for it at every boot and report "wait-online" as failed.
    networking.networkmanager.unmanaged = [ "mac:ac:de:48:00:11:22" ];
  };
}
