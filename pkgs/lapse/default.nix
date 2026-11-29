{
  fetchFromGitHub,
  stdenv,
  lib,
  cmake,
  ffmpeg_9-headless,
  pkgconf,
  fftw,
  libfvad,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "lapse";
  version = "2.5.1";
  src = fetchFromGitHub {
    owner = "Schwponaco-org";
    repo = "lapse";
    rev = "v${finalAttrs.version}";
    sha256 = "sha256-kcPVS9IVA+Vr8Mq9bdW0rFvOhBMYNmFcx6Jz7uiq2XQ=";
  };
  doCheck = true;
  buildInputs = [cmake ffmpeg_9-headless pkgconf fftw libfvad];
  makeFlags = ["PREFIX=$(out)" "LAPSE_DEPS_PREFIX=${ffmpeg_9-headless}"];
})
