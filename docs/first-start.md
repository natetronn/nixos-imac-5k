# First start

## Starting NixOS

Hold **Option** while the iMac turns on and choose **EFI Boot**. To make it the default, hold **Control** while clicking it. A macOS
upgrade can set the default back to macOS; do the same again.

The menu that follows is Limine. It lists the system and its earlier versions, to go back to after a change that went wrong. Each
has an extra entry, `no-gpu`: slow, but it gives a picture if the graphics card doesn't start.

The menu waits five seconds. After a full shutdown a Bluetooth keyboard may not be connected in time to choose something: use one with a
cable.

macOS isn't in Limine's menu. It is in Apple's, under Option.

## What to expect

- The desktop is on **two screens** side by side, each half of the panel. [The 5K display](5k-display.md) joins them.
- After the first login the scale changes to 250%.
- Check the sound, Wi-Fi and Bluetooth in the panel's bottom right corner.

## Changing the system

The config is in `/etc/nixos`. The installer made it as root; make it yours once, so you can edit it as yourself:

```sh
sudo chown -R "$USER": /etc/nixos
```

After a change:

```sh
sudo nixos-rebuild switch --flake /etc/nixos
```

To keep your changes somewhere safe, see [Save your changes](make-it-yours.md#save-your-changes).

Next: [The 5K display](5k-display.md)
