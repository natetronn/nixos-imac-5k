# "Tuned Speakers": a second output for the built-in speakers, with the sound processing macOS applies to them.
#
# The iMac20,1 has four speakers on four channels: 0 and 1 the left and right low ones, 2 and 3 the left and right high
# ones. The plain speaker output sends the same full sound to all four. This one splits it (a crossover: lows to the low
# speakers, highs to the high ones), and adds macOS's equalizer, compressor and limiters for this model.
#
# The tuning is one file from the KaiT2en project (https://kait2en.org, by André Eikmeyer, GPL-3.0-or-later), its
# profile for the iMac20,1, pinned to one commit and downloaded while building. It runs in PipeWire, with the LSP
# plugins from nixpkgs. Changed from the original:
#   - the output is named by its position on the card (FL, FR, RL, RR, as in the card's own list), and PipeWire may not
#     remix it, so each part of the sound can only reach the speakers it was made for;
#   - it stays silent when the speaker device is missing, and never moves to another output;
#   - when it can't be loaded (a plugin that no longer fits, say), PipeWire starts without it ("nofail");
#   - it starts at 40% volume, and is never picked as the default by itself: it is chosen in the volume menu.
# The plain output stays in the list, for comparing the two.
{ config, lib, pkgs, ... }:
let
  graph = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/kaiT2en/KaiT2en-NixOS/6170869b25c1e98d688a65822ff62b5e89c6e7bb/dsp/profiles/imac20_1/graph.json";
    hash = "sha256-jXXoWfYkr2GeVdjX4dY1ZWCTLwpumxAAE43z5R4lVgg=";
  };
in
{
  options.imac5k.audio.tunedSpeakers = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      A second output, "Tuned Speakers", with macOS's sound processing for the iMac20,1's speakers. Turn it off on any
      other model: the tuning is for these speakers only.
    '';
  };

  config = lib.mkIf config.imac5k.audio.tunedSpeakers {
    services.pipewire.extraLv2Packages = [ pkgs.lsp-plugins ];
    services.pipewire.configPackages = [
      (pkgs.runCommand "imac-speaker-dsp" { nativeBuildInputs = [ pkgs.jq ]; } ''
        mkdir -p "$out/share/pipewire/pipewire.conf.d"
        jq '
          # A changed layout upstream stops the build here instead of sending sound to the wrong speakers
          if .["playback.props"]["audio.position"] != ["AUX0", "AUX1", "AUX2", "AUX3"]
            or .["filter.graph"].outputs != ["ControlFreakLF_0_1:out_l", "ControlFreakLF_0_1:out_r", "ControlFreakHF_2_3:out_l", "ControlFreakHF_2_3:out_r"]
          then error("the speaker layout of the KaiT2en graph is not the expected one") else . end
          | .["node.description"] = "Tuned Speakers" | .["media.name"] = "Tuned Speakers"
          | .["capture.props"] |= (del(.["priority.session"]) + { "node.description": "Tuned Speakers", "state.default-volume": 0.064 })   # linear: 40% on the volume slider (0.4 cubed)
          | .["playback.props"] += {
              "node.description": "Tuned Speakers Out", "media.name": "Tuned Speakers Out",
              "target.object": "alsa_output.hw_Audio_0", "node.dont-fallback": true, "node.dont-move": true, "node.linger": true,
              "audio.position": ["FL", "FR", "RL", "RR"], "stream.dont-remix": true
            }
          | { "context.modules": [ { name: "libpipewire-module-filter-chain", args: ., flags: ["nofail"] } ] }
        ' ${graph} > "$out/share/pipewire/pipewire.conf.d/90-imac-speaker-dsp.conf"
      '')
    ];
  };
}
