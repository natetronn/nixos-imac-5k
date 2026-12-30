{
  description = "NixOS and KDE Plasma on the 27-inch 2020 iMac (iMac20,1, T2, 5K): a module with the hardware fixes and a starter config";

  # flake.lock pins the versions these patches and fixes were tested with
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, nixos-hardware }: {
    # The fixes, for any NixOS config: every one has a switch under `imac5k` (docs/fixes.md)
    nixosModules.default = {
      imports = [
        nixos-hardware.nixosModules.apple-t2
        nixos-hardware.nixosModules.common-cpu-intel-cpu-only   # the processor's own graphics aren't wired to the display
        nixos-hardware.nixosModules.common-gpu-amd
        nixos-hardware.nixosModules.common-pc-ssd
        ./modules
      ];
    };

    # nix flake init -t github:YOUR-NAME/nixos-imac-5k   (YOUR-NAME: your GitHub name, for your fork)
    templates.default = {
      path = ./starter;
      description = "A small NixOS config for the iMac20,1: Plasma, Firefox and the iMac's fixes";
    };

    # The starter config, built from this checkout, to test changes: once as shipped, once with every switch on
    nixosConfigurations =
      let
        starter = extra: nixpkgs.lib.nixosSystem {
          modules = [ self.nixosModules.default ./starter/configuration.nix ./starter/disk.nix extra ];
        };
      in
      {
        starter = starter { };
        everything = starter ({ lib, ... }: {
          imac5k.display.joinHalves = lib.mkForce true;
          imac5k.appleKeyboard = { enable = true; address = "00:00:00:00:00:00"; };
          imac5k.audio.bluetoothTakesOver = true;
          imac5k.kernel73 = true;
          imac5k.wired = { wifiOffWhenPluggedIn = true; wakeOnLan = true; };
        });
      };
  };
}
