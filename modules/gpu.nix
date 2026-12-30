# The Radeon Pro 5300 held at its top clock, on kernels before 7.3.
# With automatic power management it stayed at 300 MHz there, 99% busy, and the 5K desktop lagged. The likely cause is
# t2linux patch 6001, which isn't in the 7.3 kernel. On 7.3 the clock is automatic and rises when there is work.
# Measured on one iMac, held at the top: 1650 MHz, about 36 W and 59 °C at the desktop.
{ config, lib, ... }:
{
  options.imac5k.gpuTopClock = lib.mkOption {
    type = lib.types.bool;
    default = lib.versionOlder config.boot.kernelPackages.kernel.version "7.3";
    defaultText = lib.literalMD "on for kernels before 7.3";
    description = "Hold the GPU at its top clock, because it otherwise stays at its lowest on kernels before 7.3.";
  };

  config = lib.mkIf config.imac5k.gpuTopClock {
    services.udev.extraRules = ''
      SUBSYSTEM=="drm", KERNEL=="card[0-9]*", DRIVERS=="amdgpu", ATTR{device/power_dpm_force_performance_level}="high"
    '';
  };
}
