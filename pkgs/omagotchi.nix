{
  buildOmarchyPlugin,
  fetchFromGitHub,
}:

buildOmarchyPlugin {
  pname = "omagotchi";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "SLcode777";
    repo = "omagotchi";
    rev = "c04d94aa4b0d17fe9ea906928325c4eaa5166bbb";
    hash = "sha256-TCQw9TAbc4sIWd4pKcoAvLAfe0t6tL5paa15crC9Cu4=";
  };
}
