{config, ...}: let
  serviceDomain = "unmanic.home.a4blue.me";
in {
  ####
  # Main Config
  ####
  modules.unmanic.enable = true;
  ####
  # Permissions
  ####
  users.users.a4blue.extraGroups = ["render" "video"];
  ####
  # Impermanence
  ####
  environment.persistence."${config.modules.impermanenceExtra.defaultPath}" = {
    directories = [
      {
        directory = "/var/lib/unmanic";
        mode = "0777";
        user = "nobody";
        group = "nogroup";
      }
    ];
  };
  ####
  # Systemd Service start after mount
  ####
  systemd.services.${config.virtualisation.oci-containers.containers.unmanic.serviceName} = {
    after = ["LargeMedia.mount" "bcachefs-large-media-mount.service"];
  };
  ####
  # Tmpfiles
  ####
  systemd.tmpfiles.settings."unmanic-tmp"."/var/cache/unmanic"."d" = {
    mode = "0777";
    user = "a4blue";
    group = "LargeMediaUsers";
  };
  ####
  # Nginx
  ####
  services.nginx.virtualHosts."${serviceDomain}" = {
    forceSSL = true;
    useACMEHost = "home.a4blue.me";
    http2 = true;
    http3 = true;
    quic = true;
    locations."/" = {
      recommendedProxySettings = true;
      proxyWebsockets = true;
      proxyPass = "http://127.0.0.1:${builtins.toString config.modules.unmanic.port}/";
      # TODO migrate to oauth proxy
      extraConfig = ''
        auth_basic           "Unmanic";
        auth_basic_user_file /var/lib/nginx/unmanic;
      '';
    };
  };
}
