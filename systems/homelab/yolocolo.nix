{config, ...}: {
  systemd.network.networks = {
    "enp87s0" = {
      enable = true;
      #DHCP = false;
      address = ["2001:67c:20a1:1561:e83:f6ff:fe7d:732e"];
      networkConfig = {
        IPv6AcceptRA = "yes";
        IPv6PrivacyExtensions = "no";
        DHCP = "no";
      };
      matchConfig = {Name = "enp87s0";};
    };
  };
  systemd.network.enable = true;
  networking.interfaces."enp87s0".macAddress = "0C:83:F6:7D:73:2E";
  networking.useDHCP = false;
  networking.useNetworkd = false;
}
