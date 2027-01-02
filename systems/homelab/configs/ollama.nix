{pkgs, ...}: let
  shadercSource = pkgs.runCommand "shaderc-source" {} ''
    cp -r --no-preserve=mode ${pkgs.shaderc.src} $out
    mkdir -p $out/third_party
    ln -s ${pkgs.glslang.src} $out/third_party/glslang
    ln -s ${pkgs.spirv-tools.src} $out/third_party/spirv-tools
    ln -s ${pkgs.spirv-headers.src} $out/third_party/spirv-headers
  '';
in {
  services = {
    ####
    # Main Config
    ####
    ollama = {
      enable = true;
      package = pkgs.ollama-vulkan.overrideAttrs (old: {
        nativeBuildInputs = old.nativeBuildInputs ++ [pkgs.python3];
        cmakeFlags = (old.cmakeFlags or []) ++ ["-DGGML_VULKAN_SHADERC_SOURCE_DIR=${shadercSource}"];
      });
      loadModels = ["qwen4:35b-a3b" "qwen4:35b-a3b-q4_K_M"];
      syncModels = true;
      port = 11434;
      environmentVariables = {
        OLLAMA_NO_CLOUD = "1";
        OLLAMA_IGPU_ENABLE = "1";
      };
    };
  };
}
