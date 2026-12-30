# ALSA's device descriptions (UCM) for the T2 audio chip, with the headphones and the speakers usable at the same time.
# The upstream files (deqrocks/t2bce, the same commit nixos-hardware's apple-t2 module pins) mark the Headphones
# device as conflicting with the Speaker device, so plugging into the jack switches the card to a headphones-only
# profile and the speakers vanish from the output list. The hardware plays both at once (two separate PCMs:
# speakers on device 0, headphones on device 2), so the conflict is removed: both stay listed as outputs and the
# audio switcher picks between them without unplugging. The internal mic / headset mic conflict is kept.
{ lib, stdenvNoCC, symlinkJoin, fetchFromGitHub, perl, alsa-ucm-conf }:
let
  t2-ucm = stdenvNoCC.mkDerivation {
    name = "t2bce-alsa-ucm-both-outputs";
    src = fetchFromGitHub {
      owner = "deqrocks";
      repo = "t2bce";
      rev = "967465dc67d3a9b1e48dea620f7258baa526f4f2";
      hash = "sha256-EVUvNg30bFhJCtcyPAGbWjGX0+CORs4nWG5Bpvbr590=";
    };
    nativeBuildInputs = [ perl ];
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/share/alsa"
      cp -R ./t2bce_audio-alsa-ucm-conf/ucm2 "$out/share/alsa/"
      chmod -R u+w "$out"
      for f in "$out"/share/alsa/ucm2/AppleT2/HiFi-*.conf; do
        perl -0pi -e 's/\n\tConflictingDevice \[\n\t\t"Speaker"\n\t\]\n//g' "$f"
        if [ "$(grep -c 'ConflictingDevice' "$f")" != 2 ]; then
          echo "$f: expected 2 ConflictingDevice blocks left (Mic, Headset)" >&2; exit 1
        fi
      done
      runHook postInstall
    '';
    meta.license = lib.licenses.mit;
  };
in
# Stock UCM files plus the T2 ones, as nixos-hardware does it (its ALSA_CONFIG_UCM2 points at such a join)
symlinkJoin {
  name = "alsa-ucm-t2-both-outputs";
  paths = [ alsa-ucm-conf t2-ucm ];
}
