{config, ...}: {
  ####
  # Main Config
  ####
  services.blocky = {
    enable = true;
    enableConfigCheck = true;
    settings = {
      prometheus.enable = true;
      prometheus.path = "/metrics";
      ports = {
        dns = 53;
        tls = 853;
        http = 4000;
      };
      certFile = "/nix/secret/blocky_cert/blocky.crt";
      keyFile = "/nix/secret/blocky_cert/blocky.key";
      log.level = "warn";
      upstreams.groups.default = [
        "https://ns1.at.dns.opennic.glue"
        "tcp-tls:ns1.ca.dns.opennic.glue"
        "tcp-tls:ns4.de.dns.opennic.glue:5350#kekew.info"
        "tcp-tls:ns5.de.dns.opennic.glue#opennic-ns.egelhaus.de"
        "tcp-tls:ns29.de.dns.opennic.glue#morbitzer.de"
        "tcp-tls:ns5.fi.dns.opennic.glue#dns.froth.zone"
        "tcp-tls:ns8.fr.dns.opennic.glue#opennic.i2pd.xyz"
      ];
      bootstrapDns = [
        {
          upstream = "https://ns1.at.dns.opennic.glue";
          ips = ["37.252.191.197" "2a00:63c1:10:197::2"];
        }
        {
          upstream = "tcp-tls:ns1.ca.dns.opennic.glue";
          ips = ["148.113.235.58" "2607:5300:205:300::28a5"];
        }
        {
          upstream = "tcp-tls:ns4.de.dns.opennic.glue:5350#kekew.info";
          ips = ["80.153.146.105" "2003:a:812:5700::6"];
        }
        {
          upstream = "tcp-tls:ns5.de.dns.opennic.glue#opennic-ns.egelhaus.de";
          ips = ["2a01:239:37b:9d00::2"];
        }
        {
          upstream = "tcp-tls:ns29.de.dns.opennic.glue#morbitzer.de";
          ips = ["194.36.144.87" "2a03:4000:4d:c92:88c0:96ff:fec6:b9d"];
        }
        {
          upstream = "tcp-tls:ns5.fi.dns.opennic.glue#dns.froth.zone";
          ips = ["95.216.99.249" "2a01:4f9:2b:1305::2"];
        }
        {
          upstream = "tcp-tls:ns8.fr.dns.opennic.glue#opennic.i2pd.xyz";
          ips = ["91.190.185.43" "2001:470:1f15:b80::53"];
        }
      ];
      customDNS = {
        customTTL = "5m";
        filterUnmappedTypes = true;
        rewrite = {
          "home" = "internal";
          "lan" = "internal";
        };
        mapping = {
          "fritz.box" = "192.168.178.1";
          "homelab.internal" = "192.168.178.65";
          "home.a4blue.me" = "192.168.178.65";
        };
      };
      blocking = {
        denylists = {
          ads = [
            "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts"
            "https://perflyst.github.io/PiHoleBlocklist/SmartTV.txt"
            "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/wildcard/pro.txt"
            "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/wildcard/tif.txt"
            "https://perflyst.github.io/PiHoleBlocklist/AmazonFireTV.txt"
            "https://perflyst.github.io/PiHoleBlocklist/SessionReplay.txt"
            "https://perflyst.github.io/PiHoleBlocklist/android-tracking.txt"
          ];
        };
        clientGroupsBlock = {
          default = ["ads"];
        };
        loading = {
          maxErrorsPerSource = -1;
          downloads = {
            attempts = 10;
            cooldown = "5m";
          };
        };
      };
      caching = {
        prefetching = true;
        prefetchExpires = "2h";
        cacheTimeNegative = "1m";
        minTime = "10m";
      };
    };
  };
  ####
  # Firewall
  ####
  networking.firewall.allowedTCPPorts = [config.services.blocky.settings.ports.dns config.services.blocky.settings.ports.tls];
  networking.firewall.allowedUDPPorts = [config.services.blocky.settings.ports.dns config.services.blocky.settings.ports.tls];
  ####
  # Prometheus
  ####
  services.prometheus.scrapeConfigs = [
    {
      job_name = "blocky";
      static_configs = [
        {
          targets = [
            "localhost:${toString config.services.blocky.settings.ports.http}"
          ];
        }
      ];
    }
  ];
}
