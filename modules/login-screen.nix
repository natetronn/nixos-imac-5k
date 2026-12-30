# Plasma's login screen starts again after a crash. It is drawn by its own copy of KWin, which now and then crashes while
# starting (seen with Plasma 6.8.3, when the mouse moved at that moment). Nothing restarted it, and the screen stayed black.
{ config, lib, ... }:
{
  options.imac5k.loginScreenRestart = lib.mkOption {
    type = lib.types.bool;
    default = config.services.displayManager.plasma-login-manager.enable;
    defaultText = lib.literalExpression "config.services.displayManager.plasma-login-manager.enable";
    description = "Restart Plasma Login Manager's screen after a crash instead of leaving it black.";
  };

  config = lib.mkIf config.imac5k.loginScreenRestart {
    # StartLimitIntervalSec = 0: the greeter starts again before the new compositor is up, and must keep trying
    systemd.user.services = lib.genAttrs [ "plasma-login-kwin_wayland" "plasma-login" "plasma-wallpaper" ] (_: {
      overrideStrategy = "asDropin";
      enableDefaultPath = false;   # only the restart settings: don't add a PATH to the units
      unitConfig.StartLimitIntervalSec = 0;
      serviceConfig = { Restart = "on-failure"; RestartSec = 2; };
    });
    # The packaged target is tied (BindsTo) to the compositor and the greeter, so a crash of either stopped all of it. A
    # drop-in can't undo that, so this replaces the target with the same one without the tie.
    systemd.user.targets."plasma-login-wayland" = {
      requires = [ "plasma-login-kwin_wayland.service" "plasma-login.service" ];
      wants = [ "plasma-wallpaper.service" ];
    };
  };
}
