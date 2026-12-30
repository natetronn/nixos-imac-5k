# Sound. Speakers and headphones work with the apple-t2 module alone; these make them nicer to use.
{ config, lib, pkgs, ... }:
let
  cfg = config.imac5k.audio;
in
{
  options.imac5k.audio = {
    bothOutputs = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Keep the speakers in the list of outputs while headphones are plugged in, to switch without unplugging.";
    };
    largerBuffers = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Sound buffers of at least 1024 samples (21 ms): with smaller ones the headphone jack crackles.";
    };
    bluetoothTakesOver = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Bluetooth headphones or speakers become the default output when they connect.";
    };
  };

  config = lib.mkMerge [
    {
      services.pipewire = {
        enable = lib.mkDefault true;
        alsa.enable = lib.mkDefault true;
        pulse.enable = lib.mkDefault true;
      };
      # The jack is called "Wired Headphones" instead of "Apple Audio Device Headphones"
      services.pipewire.wireplumber.extraConfig."90-imac-names"."monitor.alsa.rules" = [{
        matches = [{ "node.name" = "alsa_output.pci-0000_04_00.3.HiFi__Headphones__sink"; }];
        actions.update-props."node.description" = "Wired Headphones";
      }];
    }
    (lib.mkIf cfg.bothOutputs {
      # The apple-t2 module passes this variable on to PipeWire and WirePlumber
      environment.variables.ALSA_CONFIG_UCM2 =
        lib.mkForce "${pkgs.callPackage ./t2-audio-ucm.nix { }}/share/alsa/ucm2";
    })
    (lib.mkIf cfg.largerBuffers {
      # Some apps ask for less. At 512 samples the jack's output failed about 30 times a second (`pw-top`, column ERR)
      services.pipewire.extraConfig.pipewire."90-imac-buffer"."context.properties"."default.clock.min-quantum" = 1024;
    })
    (lib.mkIf cfg.bluetoothTakesOver {
      services.pipewire.wireplumber.extraScripts."custom/bluetooth-output-default.lua" =
        builtins.readFile ./bluetooth-output-default.lua;
      services.pipewire.wireplumber.extraConfig."90-bluetooth-output-default" = {
        "wireplumber.components" = [{
          name = "custom/bluetooth-output-default.lua";
          type = "script/lua";
          provides = "custom.bluetooth-output-default";
        }];
        "wireplumber.profiles".main."custom.bluetooth-output-default" = "required";
      };
    })
  ];
}
