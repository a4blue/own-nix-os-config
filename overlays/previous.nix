{inputs, ...}: {
  nixpkgs.overlays = [
    (_final: prev: {
      #python313 = prev.python313.override {
      #  packageOverrides = pyfinal: pyprev: {
      #    pyrate-limiter = pyprev.pyrate-limiter.overridePythonAttrs (old: {
      #      disabledTests = [
      #        # failing
      #        "test_limiter_01"
      #        "test_limiter_async_factory_get"
      #        "test_bucket_flush"
      #        "test_bucket_leak"
      #      ];
      #    });
      #  };
      #};
      mnamer2 = prev.callPackage ../packages/mnamer-fork/mnamer2.nix {};
      linux-firmware = prev.linux-firmware.overrideAttrs (_old: {
        version = "20261124";
        src = prev.fetchFromGitLab {
          owner = "kernel-firmware";
          repo = "linux-firmware";
          tag = "20261124";
          hash = "sha256-7iWet8RejUgm9L2oiZkUiWoW7NvtKZ+fBaVDFgGLcnM=";
        };
      });
      #gnustep-base =inputs.nixpkgs-stable.legacyPackages.${prev.stdenv.hostPlatform.system}.gnustep-base;
      #bottles =inputs.fix.legacyPackages.${prev.stdenv.hostPlatform.system}.bottles;
      #llama-cpp = inputs.nixpkgs-old.legacyPackages.${prev.stdenv.hostPlatform.system}.llama-cpp;
      #ollama-vulkan = inputs.nixpkgs-old.legacyPackages.${prev.stdenv.hostPlatform.system}.ollama-vulkan;
      #inherit (inputs.fix.legacyPackages.${prev.stdenv.hostPlatform.system}) unrar-wrapper unar gnustep-base;
      #openldap = prev.openldap.overrideAttrs (_: {
      #  doCheck = false;
      #});
    })
  ];
}
