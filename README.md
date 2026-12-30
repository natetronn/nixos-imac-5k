# NixOS on the 27-inch 5K iMac (2020, T2)

NixOS and KDE Plasma on an **iMac20,1**, next to a small macOS, with the 5K panel working as one screen. This repo has:

- **a starter config** ([`starter/`](starter)): a small NixOS setup with plain Plasma and Firefox, to install and then make your own;
- **a module** ([`modules/`](modules)) with the hardware fixes, each with its own switch, also for a NixOS config you already have;
- **a guide**, from macOS to a working desktop.

**Use it through your own fork.** It comes from my own iMac and is a starting point, not something to depend on: your system then
gets the fixes from your copy, and its updates straight from NixOS. I may improve this repo, but I don't promise updates or support.

## Status

| | |
|---|---|
| In daily use on | one iMac20,1: Core i5-10500, 8 GB, Radeon Pro 5300, since December 2026 |
| Tested here | the starter config and all the switches build with the versions in `flake.lock` |
| Tested in a virtual machine | the partitioning, formatting and installing from the guide, with Apple's partitions left unchanged. Starting the T2 kernel from the Limine menu, and logging in to the Plasma desktop |
| Can't be tested there | what needs the real hardware: Apple's boot menu and Secure Boot settings, the T2 chip, Wi-Fi and Bluetooth, sound, the GPU and the 5K display. The fixes for these come from the iMac above, where they work |
| On trial | the newer [7.3 kernel](docs/kernel-cache.md#the-73-kernel-on-trial), off unless you turn it on. Since 2026-12-30 on the iMac above |
| Not tested | the whole guide from start to finish on a real iMac. It was put together afterwards, from that iMac's setup and t2linux's guide |
| Other models | an iMac20,2, or a 20,1 with another Radeon Pro, may need changes. Older 5K iMacs have no T2 chip: this isn't for them |

If you follow the guide and something is different, please open an issue.

**Works:** 5K, Wi-Fi, Bluetooth, speakers (also with [macOS's own tuning](docs/fixes.md#tuned-speakers)), headphones, the GPU.
**Doesn't:** sleep (turned off here), and fast scrolling can show a [tear down the middle of the screen](docs/5k-display.md#the-tear).

## The guide

1. [Before you start](docs/before-you-start.md): macOS, disk space, Secure Boot, the installer USB stick
2. [Install](docs/install.md)
3. [First start](docs/first-start.md)
4. [The 5K display](docs/5k-display.md): one screen instead of two halves

And when you need them:

- [The kernel: with or without the cache](docs/kernel-cache.md): downloading it or compiling it yourself
- [What each fix does](docs/fixes.md), its switch, and when it can go
- [Apple Bluetooth keyboard](docs/apple-keyboard.md), also shared with macOS
- [Make it yours](docs/make-it-yours.md): apps, shell, look, updates, saving your changes
- [Troubleshooting](docs/troubleshooting.md)

## Fork it first

Press **Fork** at the top of this page on GitHub. Wherever the guide says `YOUR-NAME`, put your own GitHub name, so that this:

```nix
nixos-imac-5k.url = "github:YOUR-NAME/nixos-imac-5k";
```

points at your fork. Nothing in it changes unless you change it, and you can adapt the fixes there.

The fork only holds the fixes. Your own settings, such as your user name and apps, are in `/etc/nixos` on the iMac and don't end up in
it. That matters because a fork of a public repo is always public.

No GitHub account? Copy the `modules` and `patches` folders into your config, as described below.

## Already on NixOS?

Add your fork to your flake:

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-imac-5k.url = "github:YOUR-NAME/nixos-imac-5k";   # YOUR-NAME: your own GitHub name
    nixos-imac-5k.inputs.nixpkgs.follows = "nixpkgs";       # your nixpkgs, not the fork's
  };

  outputs = { nixpkgs, nixos-imac-5k, ... }: {
    nixosConfigurations.imac = nixpkgs.lib.nixosSystem {
      modules = [
        nixos-imac-5k.nixosModules.default
        ./configuration.nix
      ];
    };
  };
}
```

Or copy the `modules` and `patches` folders into your config, next to each other. Import `./modules`, and the four nixos-hardware
modules that [`flake.nix`](flake.nix) lists.

Either way:

- nixos-hardware's `apple-t2` module is part of it, so don't import that a second time.
- It expects Plasma, and `nixpkgs.config.allowUnfree = true` for Apple's Wi-Fi firmware.
- It trusts [soopyc's cache](https://cache.soopy.moe) of T2 kernels, unless you set `imac5k.t2Cache = false` ([what that means](docs/kernel-cache.md)).
- It sets up the Limine boot loader. To keep your own, set `imac5k.boot.limine = false`.
- With another nixpkgs than the one in this repo's `flake.lock`, the cache may not have your kernel, and the KWin patches need
  KWin 6.8.

All the switches: [docs/fixes.md](docs/fixes.md).

## Credits

- [t2linux](https://t2linux.org) for the kernel patches, the [installer](https://github.com/t2linux/nixos-t2-iso) and the
  [wiki](https://wiki.t2linux.org/distributions/nixos/home/), which this guide builds on
- [soopyc](https://github.com/soopyc) for the [binary cache](https://cache.soopy.moe) with ready-made T2 kernels, and for maintaining
  the T2 kernel package in nixos-hardware
- [nixos-hardware](https://github.com/NixOS/nixos-hardware/tree/master/apple/t2) for the `apple-t2` module
- Xaver Hugl for KWin's [tiled display support](https://invent.kde.org/plasma/kwin/-/merge_requests/1174)
- [deqrocks/t2bce](https://github.com/deqrocks/t2bce) for the T2 driver and sound files
- [KaiT2en](https://kait2en.org) (André Eikmeyer) for the iMac20,1's speaker tuning
- [kfiz](https://github.com/kfiz) for the [draft](https://github.com/NixOS/nixos-hardware/pull/2136) that the 7.3 kernel comes from

## License

MIT, except the patches in `patches/kwin`, which are under the licenses of the KWin files they change
([details](patches/kwin/README.md)). The speaker tuning isn't in this repo: it is downloaded from KaiT2en while building, and is under
the GPL (version 3 or later).
