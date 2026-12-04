{
  buildOmarchyPlugin,
  fetchFromGitHub,
  rustPlatform,
}:

let
  version = "0.1.9";
  src = fetchFromGitHub {
    owner = "wesleygrimes";
    repo = "omastorm";
    tag = "v${version}";
    hash = "sha256-+i45k+YaerQTghryB9fJEKs/iX/EOFctQWppT8tOAyA=";
  };

  # The NEXRAD engine the radar UI drives. Upstream fetches it as a pinned
  # GitHub release at first launch; the Nix package builds it from the repo's
  # own Cargo.lock instead (engine-0.1.5 in the release pin).
  engine = rustPlatform.buildRustPackage {
    pname = "omastorm-engine";
    version = "0.1.5";
    inherit src;

    cargoLock.lockFile = "${src}/Cargo.lock";
    doCheck = false;

    # The build script embeds the vendored Natural Earth geography and the
    # GeoNames gazetteer; the repo ships them gzipped with a SHA256SUMS
    # manifest, and extract-fixtures.sh unpacks and verifies them.
    postPatch = ''
      bash scripts/extract-fixtures.sh
    '';
  };
in
buildOmarchyPlugin {
  pname = "omastorm";
  version = "0.1.9";
  inherit src;

  runtimeInputs = [ engine ];

  # The release download and its sha256 check are replaced by the engine the
  # Nix package built from the same source.
  postPatch = ''
        substituteInPlace scripts/fetch-engine.sh \
          --replace-fail 'cd "$(dirname "$0")/.."' 'cd "$(dirname "$0")/.."
    # The Nix package ships this engine built from the same source; skip the
    # pinned release download.
    if [[ -x ${engine}/bin/omastorm-engine ]]; then
      [[ ''${1:-} == --print-path ]] && printf "%s\n" "${engine}/bin/omastorm-engine"
      exit 0
    fi'
  '';
}
