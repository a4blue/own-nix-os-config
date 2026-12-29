{
  config,
  inputs,
  pkgs,
  lib,
  ...
}: {
  systemd.network.networks = {
    "enp87s0" = {
      enable = true;
      dns = ["2001:67c:20a1:2228::123" "2001:67c:20a1:2228::67"];
      #DHCP = false;
      #address = ["2001:67c:20a1:1561:e83:f6ff:fe7d:732e/64"];
      networkConfig = {
        IPv6AcceptRA = "yes";
        IPv6PrivacyExtensions = "no";
        # Github still needs ipv4, wtf
        DHCP = "ipv4";
      };
      matchConfig = {Name = "enp87s0";};
    };
  };
  systemd.network.enable = true;
  networking.interfaces."enp87s0".macAddress = "0C:83:F6:7D:73:2E";
  networking.useDHCP = false;
  networking.useNetworkd = false;
  networking.nftables.enable = true;
  networking.jool.enable = true;
  networking.firewall.extraInputRules = ''
    ip6 saddr != 2001:67c:20a1::/48 reject
    tcp dport { 22, 3921, 3923 } accept
    udp dport { 3921, 3923 } accept
  '';
  services.openssh.openFirewall = lib.mkForce false;
  #networking.nftables.ruleset = ''
  #  table inet filter {
  #      chain input {
  #          # Reject external ipv6
  #          ip6 saddr 2001:67c:20a1::/48 reject
  #      }
  #  }
  #'';
  #nix.firewall.extraNftablesRules = [
  #  "ip6 saddr != 2001:67c:20a1::/48 reject"
  #];
  # copyparty
  nixpkgs.overlays = [inputs.copyparty.overlays.default];
  services.copyparty = {
    #package = inputs.copyparty.
    #package = pkgs.copyparty.override {
    # provides exiftool for bin/hooks/image-noexif.py
    #    extraPackages = [ pkgs.exiftool ];
    #  };
    enable = true;
    settings = {
      #p = "80,443";
      ftp = "3921";
    };
    #accounts = {};
    volumes = {
      "/Movies" = {
        path = "/LargeMedia/smb/Movies_1";
        access = {r = "*";};
      };
      "/Series" = {
        path = "/LargeMedia/smb/Series_1";
        access = {r = "*";};
      };
      "/Hentai" = {
        path = "/LargeMedia/smb/Hentai";
        access = {r = "*";};
      };
      "/Porn" = {
        path = "/LargeMedia/smb/Porn";
        access = {r = "*";};
      };
      "/Games" = {
        path = "/LargeMedia/smb/Games";
        access = {r = "*";};
      };
      "/Series_Unsorted" = {
        path = "/LargeMedia/smb/Series_Unsorted";
        access = {r = "*";};
      };
      "/" = {
        path = "/LargeMedia/smb/fakeroot";
        access = {r = "*";};
      };
    };
  };
  systemd.services.copyparty.after = ["bcachefs-large-media-mount.service"];
  #systemd.services.copyparty.serviceConfig.BindPaths = [
  #  "/LargeMedia/smb/Movies\ Sorted\ New"
  #  "/LargeMedia/smb/Series\ Sorted"
  #  "/LargeMedia/smb/Movies Sorted New"
  #  "/LargeMedia/smb/Series Sorted"
  #];
  #systemd.services."copyparty" = {
  #  enable = true;
  #  path = [];
  #  after = ["bcachefs-large-media-mount"];
  #  script = "";
  #};
  #networking.firewall.allowedTCPPorts = [80 443 3921 3923];
  #networking.firewall.allowedUDPPorts = [80 443 3921 3923];
}
