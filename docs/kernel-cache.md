# The kernel: with or without the cache

The iMac needs a kernel with t2linux's patches. The public NixOS cache doesn't have it, so there are two ways to get it:

| | With the T2 cache | Without it |
|---|---|---|
| How | downloaded from [cache.soopy.moe](https://cache.soopy.moe), run by [soopyc](https://github.com/soopyc), who maintains the T2 kernel package | compiled from source, by you |
| Time | a download | up to an hour on an 8-core Ryzen 7 5800X, much longer on the iMac, each time an update changes the kernel |
| Who you trust | t2linux's patches, **and** soopyc, who holds that cache's key | t2linux's patches |
| Good for | most people, and anyone with only the iMac | anyone with a faster NixOS computer, or who prefers less trust |

## What trusting the cache means

- Nix checks that a download is **signed with the cache's key**. It doesn't check that the download matches the source code.
- The key counts for **every package**, not only the kernel. If the key or the server were ever taken over, a harmful package could
  reach the iMac, and a kernel has full control of the machine.
- Nix also asks the cache about other packages that the public one doesn't have, so its owner can see some of what you install.

This is true of any extra cache, and there is no sign of anything wrong with this one. It is a choice to make knowingly.

Without the cache you still rely on t2linux's patches. Those are public, and pinned by `flake.lock`, so they can't change
unnoticed.

## With the cache

Nothing to set: `imac5k.t2Cache` is on. The cache has the kernel for the versions in this repo's `flake.lock` (checked
2026-12-29). After an update of your own it may not have it yet, and Nix then compiles it.

To see whether a kernel came from the cache:

```sh
nix path-info --sigs "$(dirname "$(readlink -f /run/current-system/kernel)")"
```

`cache.soopy.moe-1` after the path means it did. No name after it means it was built by you.

## Without the cache

In `configuration.nix`:

```nix
imac5k.t2Cache = false;
```

After that, `nixos-rebuild switch` compiles the kernel when an update changes it. To have another computer do it, see
[Build on a faster computer](make-it-yours.md#build-on-a-faster-computer).

A kernel already downloaded from the cache stays in use until an update changes the kernel.

## The 7.3 kernel, on trial

The kernel this module uses is 7.2.9. A newer one, 7.3.11, is there to try:

```nix
imac5k.kernel73 = true;
```

What is better: the GPU's speed adjusts itself, instead of being held at the top. On 7.2 it can't, because of a patch that 7.3 no longer has.

What to know first:

- **It is compiled**, also with the cache on: the cache doesn't have it (checked 2026-12-30). That takes up to an hour on a fast
  computer and very long on the iMac, so [use another computer](make-it-yours.md#build-on-a-faster-computer) if you can. Don't turn it on
  for the install.
- **It comes from a draft** for nixos-hardware ([pull request 2136](https://github.com/NixOS/nixos-hardware/pull/2136)), pinned to one
  version, so it gets no updates here until nixos-hardware has 7.3.
- **The dropped patch was also a fix** for the GPU sometimes failing to start, with a dark screen. The 5K patch should prevent that
  now. On the iMac this repo comes from, the first two cold starts were good; that is too few to be sure.

Your usual kernel stays in the boot menu as `kernel-7-2`. After turning 7.3 on, shut the iMac down, turn it on again, and check:

```sh
uname -r                                        # 7.3.11
journalctl -k -b | grep -i smu                  # "SMU is initialized successfully!"
cat /sys/class/drm/card*/device/pp_dpm_sclk     # while scrolling, the * is above 300 MHz at busy moments
```

Do that for several cold starts before you rely on it. If the screen stays dark, turn the iMac off and on again, and choose
`kernel-7-2`.

## Installing without the cache

The iMac can compile the kernel during the install, but another computer with Nix (x86-64 Linux) does it far quicker. It builds the
whole system and copies it to the installer. This way hasn't been tried on an iMac yet.

1. On the iMac, follow [Install](install.md) up to step 6, with SSH as in step 2. Also set a root password in the installer: `passwd`.
2. On the other computer, copy the config over and build it. If Nix says that `nix-command` or `flakes` is disabled there, add
   `--extra-experimental-features "nix-command flakes"` after `nix`.

```sh
scp -r root@ADDRESS:/mnt/etc/nixos imac-config
system=$(nix build --no-link --print-out-paths "path:$PWD/imac-config#nixosConfigurations.imac.config.system.build.toplevel")
nix copy --no-check-sigs --to "ssh://root@ADDRESS?remote-store=local%3Froot=/mnt" "$system"
echo "$system"
```

3. On the iMac, install what was copied, with the path the last command printed:

```sh
nixos-install --system /nix/store/...-nixos-system-imac-...
```

Then go on with the passwords at the end of [Install](install.md#6-install).
