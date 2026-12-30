# No suspend or hibernate: T2 Macs don't always wake up properly in Linux. The screen still turns off when idle.
{ config, lib, ... }:
{
  options.imac5k.noSleep = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = "Turn off suspend and hibernate for everyone.";
  };

  config = lib.mkIf config.imac5k.noSleep {
    systemd.sleep.settings.Sleep = {
      AllowSuspend = "no";
      AllowHibernation = "no";
      AllowHybridSleep = "no";
      AllowSuspendThenHibernate = "no";
    };
  };
}
