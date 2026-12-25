{
  pkgs,
  lib,
  ...
}: {
  imports = [
    ./hardware-configuration.nix

    ./yolocolo.nix

    # base stuff
    ../../modules/nixos/base.nix
    ../../modules/nixos/impermanence.nix
    ../../modules/nixos/hardening.nix
    ../../modules/nixos/home-manager-base.nix
    ./configs/remote-disk-unlocking.nix
    ./configs/podman.nix
    ./configs/large-media-mount.nix
    ./configs/lanzaboote.nix
    ./configs/internal-port-mapping.nix
    #../../modules/nixos/dashdot.nix
    #../../modules/nixos/homarr.nix
    #../../modules/nixos/unmanic.nix
    #./configs/borgbackup.nix

    # web services
    #./configs/nextcloud.nix
    #./configs/jellyfin.nix
    #./configs/forgejo.nix
    #./configs/sabnzbd.nix
    #./configs/stash.nix
    # other services
    #./configs/samba.nix
    #./configs/blocky.nix
    #./configs/fail2ban.nix
    #./configs/dynamic-dns.nix
    #./configs/acme.nix
    #./configs/postgresql.nix
    #./configs/nginx.nix

    #./configs/ncps.nix
    #./configs/keycloak.nix
    #./configs/unmanic.nix
    #./configs/seerr.nix
    #./configs/prometheus.nix
    #./configs/grafana.nix
    #./configs/mealie.nix
    #./configs/ollama.nix
    #./configs/open-webui.nix
    #./configs/litellm.nix
    #./configs/librechat.nix

    ../../configs/common
  ];
  modules.impermanenceExtra.enabled = true;
  modules.impermanenceExtra.defaultPath = "/nix/persistent";

  nixpkgs.config = {
    allowUnfreePredicate = pkg:
      builtins.elem (lib.getName pkg) [
        "unrar"
      ];
    allowUnfree = true;
    permittedInsecurePackages = [
    ];
  };

  sops = {
    age.sshKeyPaths = ["/nix/secret/initrd/sops_key"];
  };

  programs.fuse.userAllowOther = true;
  programs.yazi.enable = true;
  networking = {
    hostName = "a4bluehomelab";
    # TODO change after congress
    networkmanager.enable = false;
  };

  zramSwap.enable = true;

  hardware.enableAllFirmware = true;
  hardware.intel-gpu-tools.enable = true;

  boot = {
    tmp.cleanOnBoot = true;
    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
    };
    loader = {
      systemd-boot.enable = lib.mkForce false;
      systemd-boot.configurationLimit = 15;
      efi.canTouchEfiVariables = true;
      timeout = 10;
    };
    extraModprobeConfig = ''
      options usbcore autosuspend=-1
    '';
    kernelPackages = pkgs.linuxPackages_7_3;
    supportedFilesystems = ["bcachefs"];

    initrd = {
      systemd.emergencyAccess = true;
    };
  };

  services = {
    openssh.enable = true;
    fstrim.enable = true;
    fwupd.enable = true;
    resolved.settings.Resolve.FallbackDNS = ["8.8.8.8" "1.1.1.1" "1.0.0.1" "8.8.4.4" "9.9.9.9" "149.112.112.112"];
    yggdrasil.enable = false;
  };

  security.tpm2.enable = true;
  home-manager.users = {
    a4blue = {
      imports = [
        ./../../configs/home-manager/a4blue
        ./../../modules/home-manager/persistence.nix
      ];
      modules = {
        impermanenceExtra = {
          enabled = true;
          defaultPath = "/nix/persistent";
        };
      };
    };
  };
  home-manager.backupFileExtension = "hm-backup";

  environment.systemPackages = [
    pkgs.sbctl
  ];
}
