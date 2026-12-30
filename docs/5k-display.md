# The 5K display

The panel is 5120x2880, but it reaches the computer as two halves of 2560x2880, a *tiled display*. In Linux they are `eDP-1` (left)
and `DP-1` (right). Two things make them one screen:

1. **The kernel** turns both halves on, with t2linux's
   [5K patch](https://github.com/t2linux/linux-t2-patches/blob/65fdd4d492d7e219a05742ce4768f16e5ba4f976/7003-amdgpu-add-support-for-5K.patch).
   The module already uses a kernel that has it.
2. **KWin**, the part of Plasma that draws the screen, joins them. That needs [patches](../patches/kwin/README.md).

## Turn it on

In `/etc/nixos/configuration.nix`, change `false` to `true` in this line:

```nix
imac5k.display.joinHalves = true;
```

```sh
sudo nixos-rebuild switch --flake /etc/nixos
```

This compiles KWin, which takes a while, on the iMac or on [a faster NixOS computer](make-it-yours.md#build-on-a-faster-computer).
KWin is compiled again only when an update changes it or something it is built with. Restart the iMac afterwards.

To go back, set it to `false`, or choose the previous version in the boot menu.

## Size and colors

```nix
imac5k.display.scale = "2";   # macOS's default size; "2.5" is this module's
```

It is set at each account's first login after a change. System Settings can change it later, but there the two halves are still
listed as two screens: give both the same settings.

## The tear

While something scrolls fast, a tear can show down the middle: KWin still updates the two halves one after the other. KDE plans to
draw them together after merge request 1174, and
[some of the groundwork](https://invent.kde.org/plasma/kwin/-/merge_requests/10575) is merged.

## When it can go

When [KWin merge request 1174](https://invent.kde.org/plasma/kwin/-/merge_requests/1174) is in a KWin release and that release is in
nixpkgs, stock KWin should join the halves by itself. Patches 0001 to 0003 can then go.

Patch 0004 is a separate matter. The panel disconnects its right half when the screen turns off. Without the patch, the screen
halves and doubles again each time, and some apps crash on that. Check whether KWin handles it by then.

KDE's bug report: [427545](https://bugs.kde.org/show_bug.cgi?id=427545)
