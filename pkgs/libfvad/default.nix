{
  fetchFromGitHub,
  stdenv,
  lib,
  libtool,
  autoreconfHook,
  pkgconf,
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "libfvad";
  version = "dev";
  src = fetchFromGitHub {
    owner = "dpirch";
    repo = "libfvad";
    rev = "532ab666c20d3cfda38bca63abbb0f152706c369";
    sha256 = "sha256-TS/2ywq88AAPJEfYD5b0H7tzpAoigynsctzZodvPFzU=";
  };
  makeFlags = ["PREFIX=$(out)"];
  buildInputs = [libtool pkgconf autoreconfHook];
})
