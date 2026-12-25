{
  lib,
  config,
  ...
}:
lib.mkIf config.programs.ssh.enable {
  programs.ssh = {
    enableDefaultConfig = false;
    settings = {
      "homelab" = {
        HostName = "192.168.178.65";
        User = "a4blue";

        "UserKnownHostsFile" = "~/.ssh/homelab_known_hosts";
        "PKCS11Provider" = "/run/current-system/sw/lib/libtpm2_pkcs11.so";
      };
      "homelab-unlock" = {
        HostName = "192.168.178.65";
        User = "root";
        "UserKnownHostsFile" = "~/.ssh/homelab-unlock_known_hosts";
        "PKCS11Provider" = "/run/current-system/sw/lib/libtpm2_pkcs11.so";
      };
      "homelab-nk" = {
        HostName = "192.168.178.65";
        User = "a4blue";
        "UserKnownHostsFile" = "~/.ssh/homelab_known_hosts";
        "IdentityFile" = "~/.ssh/id_ed25519_sk_rk_9bff4ca58ab54a4c9973715e8c409e737b0df72132906345c58b885107431f4d";
      };
      "homelab-unlock-nk" = {
        HostName = "192.168.178.65";
        User = "root";
        "UserKnownHostsFile" = "~/.ssh/homelab-unlock_known_hosts";
        "IdentityFile" = "~/.ssh/id_ed25519_sk_rk_9bff4ca58ab54a4c9973715e8c409e737b0df72132906345c58b885107431f4d";
      };
      "yolocolo-unlock" = {
        HostName = "12001:67c:20a1:1561:e83:f6ff:fe7d:732e";
        User = "root";

        "UserKnownHostsFile" = "~/.ssh/yolocolo-unlock_known_hosts";
        "PKCS11Provider" = "/run/current-system/sw/lib/libtpm2_pkcs11.so";
      };
      "yolocolo" = {
        HostName = "2001:67c:20a1:1561:e83:f6ff:fe7d:732e";
        User = "a4blue";

        "UserKnownHostsFile" = "~/.ssh/yolocolo_known_hosts";
        "PKCS11Provider" = "/run/current-system/sw/lib/libtpm2_pkcs11.so";
      };
      "c3net-unlock" = {
        HostName = "2001:67c:20a1:1028:e83:f6ff:fe7d:732e";
        User = "root";

        "UserKnownHostsFile" = "~/.ssh/c3net-unlock_known_hosts";
        "PKCS11Provider" = "/run/current-system/sw/lib/libtpm2_pkcs11.so";
      };
      "c3net" = {
        HostName = "2001:67c:20a1:1028:e83:f6ff:fe7d:732e";
        User = "a4blue";

        "UserKnownHostsFile" = "~/.ssh/c3net_known_hosts";
        "PKCS11Provider" = "/run/current-system/sw/lib/libtpm2_pkcs11.so";
      };
      "*" = {
        "ForwardAgent" = "no";
        "AddKeysToAgent" = "confirm 4h";
        "Compression" = "no";
        "ServerAliveInterval" = "0";
        "ServerAliveCountMax" = "3";
        "HashKnownHosts" = "no";
        "UserKnownHostsFile" = "~/.ssh/known_hosts";
        "ControlMaster" = "no";
        "ControlPath" = "~/.ssh/master-%r@%n:%p";
        "ControlPersist" = "no";
      };
    };
  };
  home =
    if config.modules.impermanenceExtra.enabled
    then {
      persistence."${config.modules.impermanenceExtra.defaultPath}" = {
        directories = [
          ".ssh"
        ];
      };
    }
    else {};
}
