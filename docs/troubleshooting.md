# Troubleshooting

## The screen stays dark after the boot menu

The graphics card may have failed to start. Turn the iMac off completely and on again. If it keeps happening, choose `no-gpu` in the
boot menu and look for the cause:

```sh
journalctl -b -1 -k | grep amdgpu
```

`SMU: I'm not done with your previous command` is the known fault of this card
([t2linux issue 743](https://github.com/t2linux/wiki/issues/743)). The kernel this module uses has a fix for it. Check with
`uname -r` that you are on that kernel. With `imac5k.kernel73` on, choose `kernel-7-2` in the boot menu instead, and please open an issue.

## It went wrong after a change

Choose an earlier version in the boot menu. Then fix the config, or make the version you are in the default again:

```sh
sudo /run/current-system/bin/switch-to-configuration boot
```

## The iMac starts macOS, or "EFI Boot" is missing

Hold Option while it turns on, and hold Control while clicking EFI Boot to make it the default. If it isn't listed, a macOS update may
have changed the [security settings](before-you-start.md#2-allow-other-systems-to-start).

## The kernel is being compiled

The cache doesn't have the kernel for your versions, or isn't being used. During the install, check the two `--option` lines. After it,
check that `imac5k.t2Cache` isn't off, and whether you updated: the cache may not have the kernel for the newer versions yet. Compiling works too, but it takes very long on the iMac:
[another computer](make-it-yours.md#build-on-a-faster-computer) helps.

## The switch stops with "needed by the KWin swap"

The patched KWin is put in place of the stock one without compiling the rest of Plasma again. A few KDE programs still look for a stock
package, and the check found one that would be missing. Without it the login screen could stay black, so nothing was changed. Add
the package it names, without the version:

```nix
imac5k.display.extraStockPackages = [ pkgs.kdePackages.NAME ];
```

and please open an issue here, so it can be fixed for others too.

## "The KWin patches are for KWin 6.8"

An update brought a newer KWin than the patches are for. Go back to the versions you had (`cp flake.lock.old flake.lock` in
`/etc/nixos`), set `imac5k.display.joinHalves = false` for now, or see whether [this repo](make-it-yours.md#updates) has newer patches.

## Wi-Fi is missing

If a cable is plugged in and `wifiOffWhenPluggedIn` is on, that is why. Otherwise check that the firmware loaded:

```sh
journalctl -b -k | grep brcmfmac
```

## Tuned Speakers is missing, or silent

Choose the plain speakers in the volume menu: they don't depend on it. If it is missing, look for the reason:

```sh
journalctl --user -b -u pipewire | grep -i filter
```

If it is there but silent, it may not find the speakers. This should list `alsa_output.hw_Audio_0`:

```sh
pw-dump | grep hw_Audio
```

## No sound, or crackling

The outputs are in the volume menu in the panel. For crackling, run `pw-top` while it plays: a rising number under ERR means the
sound buffers run empty. `imac5k.audio.largerBuffers` is there for that.
