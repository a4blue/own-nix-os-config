{config, ...}: {
  ####
  # Main Config
  ####
  virtualisation = {
    containers.enable = true;
    containers.containersConf.settings = {network.dns_bind_port = config.virtualisation.podman.defaultNetwork.settings.dns_bind_port;};
    podman = {
      enable = true;
      dockerCompat = true;
      defaultNetwork.settings = {
        dns_enabled = true;
        dns_bind_port = 5300;
        network_interface = "podman0";
      };
    };
  };
  virtualisation.oci-containers.backend = "podman";
  # Fix for DNS Resolution
  networking.firewall.interfaces.${config.virtualisation.podman.defaultNetwork.settings.network_interface}.allowedUDPPorts = [config.virtualisation.podman.defaultNetwork.settings.dns_bind_port];
  ####
  # Permissions
  ####
  users.users.a4blue = {
    extraGroups = [
      "podman"
    ];
  };
  ####
  # Impermanence
  ####
  environment.persistence."${config.modules.impermanenceExtra.defaultPath}" = {
    directories = [
      {
        directory = "/var/lib/containers";
        mode = "0777";
        user = "root";
        group = "root";
      }
    ];
  };
}
