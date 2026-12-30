# Apple Bluetooth keyboard

1. Pair it in **System Settings > Bluetooth**.
2. Find its address: `bluetoothctl devices`
3. In `configuration.nix`:

```nix
imac5k.appleKeyboard = {
  enable = true;
  address = "12:34:56:78:9A:BC";
  # functionKeysFirst = true;   # F1 to F12 without holding Fn
};
```

The iMac then connects to the keyboard while starting, so it works at the login screen without a key press first, and it stays
connected. Keep a wired keyboard for Apple's boot menu.

## The same keyboard in macOS and NixOS

A keyboard remembers one pairing per computer, and macOS and NixOS are the same computer to it. Pairing in one breaks the other,
unless both have the same key:

1. Pair the keyboard in NixOS first, so that its files exist. Then pair it in macOS. From now on don't pair or "forget" it in either.
2. In macOS, get the pairing's **link key**: 32 letters and digits, stored in Keychain Access under the Bluetooth entries. Where
   exactly differs between macOS versions; the ArchWiki's page on
   [dual boot pairing](https://wiki.archlinux.org/title/Bluetooth#Dual_boot_pairing) keeps track.
3. In NixOS, put it in the keyboard's file, in capitals and without dashes or spaces:

```sh
sudo systemctl stop bluetooth
sudo nano /var/lib/bluetooth/IMAC-ADDRESS/KEYBOARD-ADDRESS/info   # under [LinkKey], the line Key=
sudo systemctl start bluetooth
```

The key is a secret: anyone nearby who has it can listen in on the keyboard. Don't put it in your config or in git.

If the keyboard is refused after several failed tries, turn it off for five minutes, then press a key once.
