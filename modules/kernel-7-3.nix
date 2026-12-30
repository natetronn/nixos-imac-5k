# The T2 kernel 7.3 (7.3.11), before nixos-hardware has it. Off by default: no cache has it, so it is compiled.
#
# It comes from a draft pull request for nixos-hardware, https://github.com/NixOS/nixos-hardware/pull/2136, pinned to one
# commit. The kernel's source is kernel.org's and its patches are t2linux's, both checked against the hashes in there.
#
# What it changes: t2linux dropped patch 6001, which kept the GPU at 300 MHz, so the GPU's speed is automatic
# (./gpu.nix). 6001 was also the first fix for the GPU failing to start; in 7.3 the 5K patch (7003) has to prevent
# that, by starting the display part of the GPU first.
#
# When nixos-hardware has 7.3 itself, this file can go.
{ config, lib, pkgs, ... }:
let
  draft = builtins.fetchTarball {
    url = "https://github.com/NixOS/nixos-hardware/archive/e71febfbc11944d7c8f197d975fe8265b76d1887.tar.gz";
    sha256 = "1045c5ndzgm4bb927ybba0s443g010n9c58cr54qp8wzf1pjk26v";
  };
in
{
  options.imac5k.kernel73 = lib.mkOption {
    type = lib.types.bool;
    default = false;
    description = ''
      Use the T2 kernel 7.3, on trial, with the usual one as an extra boot menu entry, kernel-7-2. It is compiled, which
      takes very long on the iMac. See docs/kernel-cache.md.
    '';
  };

  config = lib.mkIf config.imac5k.kernel73 {
    boot.kernelPackages = lib.mkForce (pkgs.linuxPackagesFor (
      pkgs.callPackage "${draft}/apple/t2/pkgs/linux-t2/latest.nix" { }
    ));
    # The kernel this module normally uses, for when a start on 7.3 goes wrong
    specialisation.kernel-7-2.configuration.imac5k.kernel73 = lib.mkForce false;
  };
}
