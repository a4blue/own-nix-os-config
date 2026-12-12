{
  fetchFromGitHub,
  buildPythonApplication,
  python313Packages,
}:
buildPythonApplication rec {
  pname = "unmanic";
  version = "0.4.1";
  #pyproject = false;
  format = "setuptools";
  #dontBuild = true;
  src = fetchFromGitHub {
    owner = "Unmanic";
    repo = "unmanic";
    rev = version;
    sha256 = "sha256-haJRHNiMPc1dHPlMEHwC2czoAAY0n9eOcwF8Bf2m47Q=";
  };
  postPatch = ''
    substituteInPlace setup.py \
      --replace-fail "versioninfo.version()" '"${version}"' \
      --replace-fail "versioninfo.dev_status()" "False"
  '';
  dependencies = with python313Packages; [
    setuptools
    schedule
    tornado
    marshmallow
    peewee_3
    peewee-migrate_1
    psutil
    requests
    requests-toolbelt
    py-cpuinfo
    json-logging
    xxhash
    watchdog
    sentry-sdk
    inquirer
    swagger-ui-py
  ];

  installPhase = ''
    runHook preInstall



    runHook postInstall
  '';
}
