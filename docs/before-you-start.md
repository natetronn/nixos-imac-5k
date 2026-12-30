# Before you start

You need:

- the iMac, with a **backup** of everything on it that matters
- a USB stick of 2 GB or more, which will be erased
- a **wired USB keyboard**. A Bluetooth one may not work in Apple's boot menu or in the installer
- a network cable if you can: it works in the installer without any setup, Wi-Fi needs an extra step

## Keep macOS

Leave a small macOS on the disk, about 80 GB. Apple's firmware updates for the Mac and its T2 chip come through macOS, and it is
something to fall back on if NixOS won't start. Install macOS's updates before going on.

## 1. Make room

In macOS, open **Disk Utility**, choose the internal disk and press **Partition**, then **+**. Choose **Add Partition**, not
"Volume".

- Name: `LINUX`
- Format: MS-DOS (FAT) or ExFAT. Not APFS: that makes it hard to tell from macOS later
- Size: everything macOS doesn't need. It can't easily be changed later

This partition only holds the space. The install replaces it. **Don't delete it in Disk Utility**: macOS would grow back into
the space.

## 2. Allow other systems to start

Apple's Secure Boot only starts macOS and Windows.

1. Turn the iMac off. Turn it on and hold **Command-R** until something appears: this is macOS Recovery.
2. Choose your user and type its password.
3. In the menu bar: **Utilities > Startup Security Utility**.
4. Set Secure Boot to **No Security**.
5. Set Allow Boot Media to **Allow booting from external or removable media**.

This needs an administrator of the macOS on the disk, one more reason to keep it. It lowers the iMac's protection against
someone who has it in their hands. A firmware password, in the same window, makes up for part of that.

## 3. Make the USB stick

Use t2linux's installer. The ordinary NixOS one lacks the drivers for the T2 chip.

1. Download `nixos-t2-iso-minimal.iso` from [t2linux/nixos-t2-iso](https://github.com/t2linux/nixos-t2-iso/releases/latest). It is fine if the
   newest one is some months old: the installed system gets its versions from the config, not from the stick.
2. Write it to the stick with [balenaEtcher](https://etcher.balena.io) or KDE's ISO Image Writer.

More detail on all three steps: [t2linux's pre-install guide](https://wiki.t2linux.org/guides/preinstall/).

Next: [Install](install.md)
