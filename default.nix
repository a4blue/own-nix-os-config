{
  pkgs ? import <nixpkgs> {},
}: rec {
  lapse = pkgs.callPackage ./pkgs/lapse {inherit libfvad;};
  # TODO lapse-tui needs ftxui v6, but nixpkgs offers v7
  lapse-tui = pkgs.callPackage ./pkgs/lapse-tui {inherit lapse;};
  # TODO peewee-migrate_1 causes a test error
  unmanic = pkgs.callPackage ./pkgs/unmanic {
    buildPythonApplication = pkgs.python313Packages.buildPythonApplication;
  };
  # Dependency for lapse
  libfvad = pkgs.callPackage ./pkgs/libfvad {};
}
