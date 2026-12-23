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
      #llama-cpp = inputs.nixpkgs-old.legacyPackages.${prev.stdenv.hostPlatform.system}.llama-cpp;
      #ollama-vulkan = inputs.nixpkgs-old.legacyPackages.${prev.stdenv.hostPlatform.system}.ollama-vulkan;
      #inherit (inputs.bcachefs-1-40-x.legacyPackages.${prev.stdenv.hostPlatform.system}) bcachefs-tools;
      #openldap = prev.openldap.overrideAttrs (_: {
      #  doCheck = false;
      #});
    })
  ];
}
