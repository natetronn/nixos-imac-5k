# For an iMac that uses a network cable. Both are off unless asked for.
{ config, lib, pkgs, ... }:
let
  cfg = config.imac5k.wired;
  nmcli = "${pkgs.networkmanager}/bin/nmcli";
  check = pkgs.writeShellScript "wifi-off-when-wired" ''
    if ${nmcli} -t -f DEVICE,TYPE,STATE device | ${pkgs.gnugrep}/bin/grep -qE '^(en|eth)[^:]*:ethernet:connected$'; then
      ${nmcli} radio wifi off
    else
      ${nmcli} radio wifi on
    fi
  '';
in
{
  options.imac5k.wired = {
    wifiOffWhenPluggedIn = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Turn Wi-Fi off while a network cable is connected, and back on when it is unplugged. Useful when the router
        gives the iMac the same address on both, which only works with one of them connected at a time.
      '';
    };
    wakeOnLan = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Let another machine turn the iMac on over the network. Needs a cable in the built-in port.";
    };
    interface = lib.mkOption {
      type = lib.types.str;
      default = "enp6s0";
      description = "The built-in network port, as `ip link` names it. Used by wakeOnLan.";
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.wakeOnLan {
      networking.interfaces.${cfg.interface}.wakeOnLan.enable = true;
    })
    (lib.mkIf cfg.wifiOffWhenPluggedIn {
      # NetworkManager runs this whenever a connection goes up or down; only wired ports (en*, eth*) count
      networking.networkmanager.dispatcherScripts = [{
        type = "basic";
        source = pkgs.writeShellScript "wifi-off-when-wired-dispatch" ''
          case "$1" in en*|eth*) ;; *) exit 0 ;; esac
          case "$2" in up|down) exec ${check} ;; esac
        '';
      }];
      # Once after boot too: NetworkManager remembers Wi-Fi as off, and a port with no cable in it reports nothing
      systemd.services.wifi-off-when-wired = {
        description = "Wi-Fi off if a cable is connected, on if not";
        after = [ "NetworkManager.service" ];
        wants = [ "NetworkManager.service" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig.Type = "exec";   # started once the script runs, so the wait below doesn't hold up the boot
        script = "sleep 15; exec ${check}";
      };
    })
  ];
}
