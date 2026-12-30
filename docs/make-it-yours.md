# Make it yours

The starter config is NixOS's own idea of a Plasma desktop: KDE's standard panel and theme (Breeze), KDE's usual apps, the bash
shell, and Firefox. From here on it is ordinary NixOS. The settings below go in `configuration.nix`, followed by
`sudo nixos-rebuild switch --flake /etc/nixos`.

## Apps

Find them on [search.nixos.org](https://search.nixos.org/packages) and add them to the list:

```nix
environment.systemPackages = with pkgs; [
  git
  libreoffice-qt6
  vlc
];
```

Some have a setting of their own that does more than install them, such as `programs.steam.enable = true;`. Search under
[Options](https://search.nixos.org/options) too.

To leave out some of what Plasma brings:

```nix
programs.kde-pim.enable = false;   # the mail and calendar apps
environment.plasma6.excludePackages = with pkgs.kdePackages; [ elisa khelpcenter ];
```

## Shell

```nix
programs.fish.enable = true;
users.users.me.shell = pkgs.fish;
```

Change `me` to your own user name, the same one as in `users.users.me` further up in `configuration.nix`. For zsh, write `zsh`
instead of `fish` in both lines. The new shell starts at your next login.

## Look

System Settings > Colors & Themes has other themes to download. To keep such settings in the config as well, look at
[Home Manager](https://github.com/nix-community/home-manager) and [plasma-manager](https://github.com/nix-community/plasma-manager).

## Save your changes

Your settings in `/etc/nixos` are separate from your fork. To keep them on GitHub as well, in a **private** repository, add `gh` to
your apps, sign in with `gh auth login` (let it set up git too), and then:

```sh
cd /etc/nixos
git init -b main
git add -A
git commit -m "My iMac"
gh repo create my-imac --private --source . --push
```

The first time, git asks for your name and email address. Later: `git add -A`, `git commit -m "What changed"`, `git push`. Once the folder
is a git repository, Nix ignores files that git doesn't know about, so `git add` new ones before a switch.

Never put passwords or keys in these files, also not in a private repository: every user of the iMac can read them.

## Updates

**NixOS and the apps** come straight from NixOS. When and how often is up to you, and they are also the security updates, so don't
leave them for long:

```sh
cd /etc/nixos
cp flake.lock flake.lock.old       # to go back to
nix flake update
nix build --dry-run .#nixosConfigurations.imac.config.boot.kernelPackages.kernel    # see below
sudo nixos-rebuild switch --flake .
```

The fourth line tells you about the kernel. `will be fetched`, or nothing at all, is good. `will be built` means the cache doesn't
have it yet, and the iMac would compile it. Waiting a few days can help, or [another computer](#build-on-a-faster-computer).

If the KWin patches don't fit a new version, the build stops and the running system stays as it is. You can then update
without them (`imac5k.display.joinHalves = false`), or go back to the versions you had: `cp flake.lock.old flake.lock`.

**The fixes** change only when your fork does. To see whether this repo has something new, open your fork on GitHub: under
**Sync fork** it offers to compare the two. Read the changes before you take them, because they become part of your system. After a
sync, or a change of your own in the fork:

```sh
nix flake update nixos-imac-5k
sudo nixos-rebuild switch --flake .
```

**macOS** needs its updates now and then as well, for Apple's firmware.

## Build on a faster computer

If you have another computer with NixOS that you can reach over SSH, it can do the compiling. The iMac only accepts packages from it
if you are a trusted user of Nix there. Put this in the iMac's `configuration.nix`, with your user name for `me`, and switch once:

```nix
nix.settings.trusted-users = [ "me" ];
```

It lets you, and programs you run, change the system without `sudo` in some ways, so leave it out if you don't need it. Then, from
the iMac:

```sh
nixos-rebuild switch --flake /etc/nixos --build-host me@other-computer --sudo
```

Change `me` to your user name on the other computer, and `other-computer` to its name or address.
