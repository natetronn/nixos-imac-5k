# Every fix for the iMac20,1, one per file. Importing this turns on the ones that suit any of these iMacs; the switches
# are under `imac5k` (listed in docs/fixes.md).
{
  imports = [
    ./t2.nix
    ./kernel-7-3.nix
    ./boot.nix
    ./gpu.nix
    ./display.nix
    ./audio.nix
    ./tuned-speakers.nix
    ./no-sleep.nix
    ./login-screen.nix
    ./apple-keyboard.nix
    ./wired.nix
  ];
}
