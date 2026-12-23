{pkgs, ...}: {
  services = {
    ####
    # Main Config
    ####
    ollama = {
      # TODO
      enable = false;
      package = pkgs.ollama-vulkan;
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
