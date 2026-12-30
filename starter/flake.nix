{
  description = "My iMac";

  inputs = {
    # The iMac's fixes, from your own fork: CHANGE YOUR-NAME to your GitHub name
    nixos-imac-5k.url = "github:YOUR-NAME/nixos-imac-5k";

    # NixOS itself and the T2 support, straight from their makers. `nix flake update` brings their updates; the fixes
    # above use the same versions.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs";
    nixos-imac-5k.inputs.nixpkgs.follows = "nixpkgs";
    nixos-imac-5k.inputs.nixos-hardware.follows = "nixos-hardware";
  };

  outputs = { nixpkgs, nixos-imac-5k, ... }: {
    # The name after `nixosConfigurations.` is what goes after the # in `--flake .#imac`; keep it the same as the
    # hostname in configuration.nix and plain `nixos-rebuild switch --flake .` finds it.
    nixosConfigurations.imac = nixpkgs.lib.nixosSystem {
      modules = [
        nixos-imac-5k.nixosModules.default
        ./disk.nix
        ./configuration.nix
      ];
    };
  };
}
