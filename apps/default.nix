{ callPackage }:
{
  hype = callPackage ./hype.nix { };
  signed = callPackage ./signed.nix { };
  disktree = callPackage ./disktree.nix { };
  monologue = callPackage ./monologue.nix { };
  gliff = callPackage ./gliff.nix { };
  folio = callPackage ./folio.nix { };
  omaview = callPackage ./omaview.nix { };
  plain = callPackage ./plain.nix { };
  fantasi = callPackage ./fantasi.nix { };
  flowtunes = callPackage ./flowtunes.nix { };
}
