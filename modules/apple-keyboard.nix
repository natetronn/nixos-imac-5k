# An Apple Bluetooth keyboard: working at the login screen without a key press to wake it, and staying connected.
# Off unless asked for. Pairing, and sharing the keyboard with macOS: docs/apple-keyboard.md
{ config, lib, pkgs, ... }:
let
  cfg = config.imac5k.appleKeyboard;
in
{
  options.imac5k.appleKeyboard = {
    enable = lib.mkEnableOption "the settings for an Apple Bluetooth keyboard";
    address = lib.mkOption {
      type = lib.types.nullOr (lib.types.strMatching "([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}");
      default = null;
      example = "12:34:56:78:9A:BC";
      description = ''
        The keyboard's Bluetooth address, from `bluetoothctl devices`. When set, the iMac connects to the keyboard at
        boot instead of waiting for a key press.
      '';
    };
    functionKeysFirst = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "F1 to F12 are function keys, and brightness, volume and media need Fn held. Off: the other way round, as in macOS.";
    };
  };

  config = lib.mkIf cfg.enable {
    hardware.bluetooth.enable = true;
    hardware.bluetooth.settings.General.FastConnectable = true;   # answers the keyboard's reconnects faster
    # The kernel drives the keyboard (hidp), not BlueZ through uhid: through uhid, the kernel's requests to the keyboard
    # (its battery level) time out right after each connect and the connection drops after login.
    hardware.bluetooth.input.General.UserspaceHID = false;
    boot.kernelModules = [ "hidp" ];
    boot.extraModprobeConfig = lib.mkIf cfg.functionKeysFirst "options hid_apple fnmode=2";

    # Keeps trying for a few minutes. Nothing waits for it: not the login screen, and not a config switch.
    systemd.services.apple-keyboard-connect = lib.mkIf (cfg.address != null) {
      description = "Connect the Apple keyboard over Bluetooth";
      after = [ "bluetooth.service" ];
      requires = [ "bluetooth.service" ];
      wantedBy = [ "bluetooth.target" ];
      path = [ pkgs.bluez pkgs.gnugrep ];
      serviceConfig.Type = "exec";
      script = ''
        for i in $(seq 1 60); do
          bluetoothctl info ${cfg.address} | grep -q 'Connected: yes' && exit 0
          timeout 10 bluetoothctl connect ${cfg.address} >/dev/null 2>&1 || true
          sleep 2
        done
      '';
    };
  };
}
