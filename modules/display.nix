# The 5K panel. To Linux it is two 2560x2880 halves (a tiled display): eDP-1 on the left, DP-1 on the right. The T2
# kernel turns both on (t2linux patch 7003); a patched KWin joins them into one 5120x2880 screen.
{ config, lib, pkgs, ... }:
let
  cfg = config.imac5k.display;
  outputs = [ "eDP-1" "DP-1" ];

  # The stock KDE packages the swap below leaves some programs pointing at
  stockPackages = pkgs.writeText "kde-packages-before-kwin-swap" (lib.concatMapStringsSep "\n" toString (
    lib.optional config.services.displayManager.plasma-login-manager.enable pkgs.kdePackages.plasma-login-manager
    ++ [ pkgs.kdePackages.plasma-workspace pkgs.kdePackages.plasma-desktop ]
    ++ cfg.extraStockPackages
  ));

  # Scale and color, set once per account. The values are in the name, so a changed value is applied again, and so is
  # joining the halves, which makes it a different screen to KWin
  screenArgs = lib.concatMap (o:
    lib.optional (cfg.scale != null) "output.${o}.scale.${cfg.scale}"
    ++ lib.optional cfg.panelColors "output.${o}.colorProfileSource.EDID") outputs;
  stamp = "imac5k-screen-${toString cfg.scale}" + lib.optionalString cfg.panelColors "-panel-colors"
    + lib.optionalString cfg.joinHalves "-joined";
in
{
  options.imac5k.display = {
    joinHalves = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        One 5120x2880 screen instead of two halves. This compiles KWin with the patches in patches/kwin (the apps and
        the rest of Plasma are not compiled).
      '';
    };
    extraStockPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      example = lib.literalExpression "[ pkgs.kdePackages.kscreenlocker ]";
      description = "Packages to add when the check before a switch says that joinHalves needs them (docs/troubleshooting.md).";
    };
    scale = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = "2.5";
      description = ''
        The screen's scale: "2.5" is 250%, a desktop the size of 2048x1152; "2" is macOS's default size. Set at each
        account's first login after a change; System Settings can change it afterwards. Null leaves it alone.
      '';
    };
    panelColors = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Take the colors from the panel's own description (it is a wide-gamut Display P3 panel). Off, colors look oversaturated.";
    };
    noExtendedBrightness = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Keep extended dynamic range (EDR) off. Only the left half supports it, so with it on, HDR content makes the
        right half brighter than the left.
      '';
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.joinHalves {
      assertions = [{
        assertion = lib.versions.majorMinor pkgs.kdePackages.kwin.version == "6.8";
        message = ''
          imac5k.display.joinHalves: the KWin patches are for KWin 6.8, and this nixpkgs has ${pkgs.kdePackages.kwin.version}.
          See docs/troubleshooting.md. To go on without them: imac5k.display.joinHalves = false.
        '';
      }];

      # The patched KWin is swapped into the finished system in place of the stock one, so Plasma and the apps built
      # against KWin aren't compiled again.
      system.replaceDependencies.replacements = [{
        oldDependency = pkgs.kdePackages.kwin;
        newDependency = pkgs.kdePackages.kwin.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            ../patches/kwin/0001-backends-drm-virtual-add-tile-information-for-output.patch
            ../patches/kwin/0002-autotests-integration-add-a-test-for-rendering-of-mi.patch
            ../patches/kwin/0003-improve-support-for-tiled-displays.patch
            ../patches/kwin/0004-keep-joined-tile-group-while-a-tile-is-missing.patch
          ];
        });
      }];

      # The swap rewrites store paths only where they are plain text. Some KDE programs also keep their own install path
      # as UTF-16 text, which goes on pointing at the stock package: the login manager starts its greeter from there. If
      # the stock package isn't on the machine, the greeter fails and the screen stays black at boot. So the stock ones
      # are kept in the system (extraDependencies) and left out of the swap (cutoffPackages).
      system.extraDependencies = [ stockPackages ];
      system.replaceDependencies.cutoffPackages = [ config.system.build.initialRamdisk stockPackages ];

      # Before every switch: each store path that a swapped package names as UTF-16 text has to be in the new system.
      # Otherwise the switch stops here, and the running system stays, instead of a black login screen at the next boot.
      system.preSwitchChecks.imac5kKwinSwap = ''
        PATH=${lib.makeBinPath [ config.nix.package pkgs.coreutils pkgs.findutils pkgs.gnugrep pkgs.gnused ]}:$PATH
        system=$1
        closure=$(nix-store -qR "$system")
        hashes=$(printf '%s\n' "$closure" | sed 's|^/nix/store/||; s|-.*||')
        # Inside the finished system this names the patched KWin: the swap rewrites this script too
        swapped=$(comm -12 <(printf '%s\n' "$closure" | sort) <(nix-store -q --referrers-closure ${pkgs.kdePackages.kwin} | sort))
        # Every store path named in the swapped packages' files; dropping the zero bytes turns UTF-16 into plain text.
        # Checks run with pipefail: "|| true" keeps a file without any path from ending the check.
        refs=$( { for p in $swapped; do
            find "$p" -path "$p/share" -prune -o -type f -size -64M -exec cat {} + 2>/dev/null
          done; } | LC_ALL=C tr -d '\000' | LC_ALL=C grep -aoE '/nix/store/[a-z0-9]{32}-[A-Za-z0-9._+-]+' | sort -u || true)
        # Those that are not in the new system (all-e hashes are placeholders some builds leave in their files)
        missing=$(comm -23 \
          <(printf '%s\n' "$refs" | sed -n 's|^/nix/store/\([a-z0-9]\{32\}\)-.*|\1|p' | grep -vx 'e\{32\}' | sort -u) \
          <(printf '%s\n' "$hashes" | sort -u) || true)
        if [ -n "$missing" ]; then
          echo "imac5k: these packages are needed by the KWin swap but are not in the new system:" >&2
          for h in $missing; do grep -m1 "^/nix/store/$h-" <<< "$refs" | sed 's/^/  /' >&2 || true; done
          echo "Add them to imac5k.display.extraStockPackages (see docs/troubleshooting.md)." >&2
          exit 1
        fi
      '';
    })

    (lib.mkIf (screenArgs != [ ]) {
      systemd.user.services.imac5k-screen = {
        description = "Set the iMac screen's scale and colors once per account";
        after = [ "plasma-plasmashell.service" ];
        wantedBy = [ "plasma-workspace.target" ];
        unitConfig.ConditionPathExists = "!%h/.local/state/${stamp}";
        serviceConfig.Type = "oneshot";
        path = [ pkgs.kdePackages.libkscreen pkgs.gnugrep pkgs.coreutils ];
        script = ''
          for i in $(seq 1 60); do
            kscreen-doctor -o 2>/dev/null | grep -q eDP-1 && break
            sleep 2
          done
          kscreen-doctor ${lib.escapeShellArgs screenArgs} && mkdir -p "$HOME/.local/state" && touch "$HOME/.local/state/${stamp}"
        '';
      };
    })

    (lib.mkIf cfg.noExtendedBrightness {
      # kscreen-doctor has no setting for it, so it is changed in KWin's saved settings before KWin starts. "Enable EDR"
      # in System Settings comes back unticked at the next login.
      systemd.user.services.imac5k-edr-off = {
        description = "Keep EDR off on the left half of the iMac's screen";
        wantedBy = [ "plasma-kwin_wayland.service" ];
        before = [ "plasma-kwin_wayland.service" ];
        serviceConfig.Type = "oneshot";
        path = [ pkgs.jq pkgs.coreutils ];
        script = ''
          f="''${XDG_CONFIG_HOME:-$HOME/.config}/kwinoutputconfig.json"
          [ -f "$f" ] || exit 0
          new=$(jq '(.[] | select(.name == "outputs") | .data[] | select(.connectorName == "eDP-1") | .edrPolicy) = "never"' "$f")
          [ "$new" = "$(jq . "$f")" ] && exit 0
          printf '%s\n' "$new" > "$f.tmp" && mv "$f.tmp" "$f"
        '';
      };
    })
  ];
}
