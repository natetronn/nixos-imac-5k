# The Radeon Pro 5300 held at its top clock.
# With automatic power management it stayed at 300 MHz, 99% busy, and the 5K desktop lagged. The likely cause is t2linux
# patch 6001 in the 7.2 kernel. t2linux dropped that patch for 7.3, so on a 7.3 kernel try turning this off.
# Measured on one iMac: 1650 MHz, about 36 W and 59 °C at the desktop.
{ config, lib, ... }:
{
  options.imac5k.gpuTopClock = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Hold the GPU at its top clock, because it otherwise stays at its lowest.";
  };

  config = lib.mkIf config.imac5k.gpuTopClock {
    services.udev.extraRules = ''
      SUBSYSTEM=="drm", KERNEL=="card[0-9]*", DRIVERS=="amdgpu", ATTR{device/power_dpm_force_performance_level}="high"
    '';
  };
}
