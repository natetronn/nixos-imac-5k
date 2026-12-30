# What each fix does

The switches go in `configuration.nix`. "Default" is what you get without setting anything; the starter config has
`joinHalves` off, for the install.

| Switch | Default | What it is for |
|---|---|---|
| `imac5k.display.joinHalves` | on | [One 5K screen](5k-display.md) instead of two halves. Compiles KWin |
| `imac5k.display.scale` | `"2.5"` | The size of things on the screen. `null` leaves it alone |
| `imac5k.display.panelColors` | on | Right colors on the wide-gamut (Display P3) panel. Otherwise they look oversaturated |
| `imac5k.display.noExtendedBrightness` | on | Only the left half can do extended brightness (EDR), so HDR video would make the halves differ |
| `imac5k.gpuTopClock` | on | The GPU stayed at its lowest speed (300 MHz) and the desktop lagged |
| `imac5k.t2Cache` | on | Download the T2 kernel instead of compiling it. [With or without](kernel-cache.md) |
| `imac5k.boot.limine` | on | The boot menu, where the Mac's firmware finds it, without changing the Mac's own boot settings |
| `imac5k.boot.noGpuEntry` | on | The `no-gpu` entry in the boot menu |
| `imac5k.noSleep` | on | T2 Macs don't always wake up in Linux. The screen still turns off |
| `imac5k.loginScreenRestart` | on | The login screen starts again if it crashes, instead of staying black |
| `imac5k.audio.bothOutputs` | on | The speakers stay in the list while headphones are plugged in |
| `imac5k.audio.largerBuffers` | on | No crackling from the headphone jack |
| `imac5k.audio.bluetoothTakesOver` | off | Bluetooth headphones become the output when they connect |
| `imac5k.appleKeyboard.enable` | off | [An Apple Bluetooth keyboard](apple-keyboard.md) that stays connected |
| `imac5k.wired.wifiOffWhenPluggedIn` | off | Wi-Fi off while a network cable is in, back on without it |
| `imac5k.wired.wakeOnLan` | off | Turn the iMac on from another computer, over the cable |

Always on: the T2 kernel, Apple's Wi-Fi and Bluetooth firmware, and ignoring the network card the T2 chip pretends to
be, which NetworkManager would otherwise wait for at every start.

The reasons are in comments in [`modules/`](../modules), one file per subject.

## The network cable

With `wifiOffWhenPluggedIn`, only one connection is up at a time. So the router can give the iMac **one fixed address for both**: enter
the hardware addresses of the cable and of Wi-Fi (`ip link` shows them) for the same IP address. Not every router allows it. In
dnsmasq, also in DD-WRT and OpenWrt, it is one line:

```
dhcp-host=AA:AA:AA:AA:AA:AA,BB:BB:BB:BB:BB:BB,imac,192.168.1.50
```

For `wakeOnLan`, send the wake-up to the cable's hardware address, for example with `wakeonlan AA:AA:AA:AA:AA:AA`.

## When they can go

| Fix | Until |
|---|---|
| Joining the halves | [KWin merge request 1174](https://invent.kde.org/plasma/kwin/-/merge_requests/1174) is released. See [the details](5k-display.md#when-it-can-go) |
| The GPU's speed | probably the 7.3 T2 kernel. The likely cause is t2linux's [patch 6001](https://github.com/t2linux/linux-t2-patches/blob/65fdd4d492d7e219a05742ce4768f16e5ba4f976/6001-drm-amd-pm-Fix-boot-problems-in-5300.patch), dropped for 7.3. nixos-hardware has [a draft](https://github.com/NixOS/nixos-hardware/pull/2136) |
| The GPU failing to start | patch 6001 is also the fix for that ([t2linux issue 743](https://github.com/t2linux/wiki/issues/743)), so after moving to 7.3 check a few cold starts |
