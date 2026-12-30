# The system. Lines marked CHANGE are the ones to look at before installing.
{ pkgs, ... }:
{
  networking.hostName = "imac";
  time.timeZone = "America/New_York";       # CHANGE: `timedatectl list-timezones` lists them
  i18n.defaultLocale = "en_US.UTF-8";       # CHANGE if needed
  services.xserver.xkb.layout = "us";       # CHANGE if needed: the keyboard layout
  console.useXkbConfig = true;

  users.users.me = {                        # CHANGE `me` to your user name
    isNormalUser = true;
    description = "Me";                     # CHANGE: the name on the login screen
    extraGroups = [ "wheel" "networkmanager" ];   # wheel: may use sudo
  };

  # ---- The iMac's fixes (docs/fixes.md lists every switch) ----
  # One screen instead of two halves. Off for the install, because it compiles KWin; docs/5k-display.md turns it on.
  imac5k.display.joinHalves = false;

  # ---- The desktop ----
  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = true;
  networking.networkmanager.enable = true;
  hardware.bluetooth.enable = true;
  services.printing.enable = true;

  programs.firefox.enable = true;
  environment.systemPackages = with pkgs; [
    git
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;   # needed: Apple's Wi-Fi and Bluetooth firmware isn't open source
  nixpkgs.hostPlatform = "x86_64-linux";

  # The release first installed. Leave it as it is, also after updates.
  system.stateVersion = "27.05";
}
