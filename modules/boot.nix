# The boot menu (Limine), on an EFI partition of NixOS's own. Apple's 300 MB one is too small for several kernels.
{ config, lib, ... }:
let
  cfg = config.imac5k.boot;
in
{
  options.imac5k.boot = {
    limine = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Boot with Limine, installed where the Mac's boot picker finds it. Off: set up a boot loader yourself.";
    };
    noGpuEntry = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "An extra boot menu entry, no-gpu, with the graphics driver off, for when the GPU fails to start.";
    };
  };

  config = lib.mkMerge [
    {
      boot.initrd.availableKernelModules = [ "xhci_pci" "thunderbolt" "nvme" "usb_storage" "usbhid" "sd_mod" ];
      boot.kernelModules = [ "kvm-intel" ];
    }
    (lib.mkIf cfg.limine {
      boot.loader.limine = {
        enable = true;
        efiSupport = true;
        maxGenerations = lib.mkDefault 10;
        # T2 Macs don't like changes to their boot settings (NVRAM), so none are made. Limine goes to the fallback path
        # EFI/BOOT/BOOTX64.EFI, which the Mac's boot picker (hold Option at power-on) lists as "EFI Boot".
        efiInstallAsRemovable = true;
      };
      boot.loader.efi.canTouchEfiVariables = false;
    })
    (lib.mkIf cfg.noGpuEntry {
      # A working screen drawn by the processor: slow at 5K, but it doesn't need the GPU to start
      specialisation.no-gpu.configuration.boot.kernelParams = [ "nomodeset" ];
    })
  ];
}
