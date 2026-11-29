{
  fetchFromGitHub,
  stdenv,
  lib,
  cmake,
  ftxui,
  lapse,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "lapse-tui";
  version = "dev";
  src = fetchFromGitHub {
    owner = "Schwponaco-org";
    repo = "lapse-tui";
    rev = "a50e2a63b9f53678ff948431510bc89c167509fe";
    sha256 = "sha256-iJTJ3Q3yNl2KOiSM3EqcY7KXNIgmbA5rKHMC45O1+3U=";
  };
  doCheck = true;
  buildInputs = [ftxui cmake lapse];
  makeFlags = ["PREFIX=$(out)"];
})
