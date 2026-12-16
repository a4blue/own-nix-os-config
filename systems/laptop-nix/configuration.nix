# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{
  pkgs,
  inputs,
  lib,
  ...
}: {
  imports = [
    ./hardware-configuration.nix

    ../../modules/nixos/base.nix
    ../../modules/nixos/hardening.nix
    ../../modules/nixos/home-manager-base.nix

    ../../configs/common
  ];

  environment.systemPackages = with pkgs; [
    gparted
    uutils-coreutils
    rsync
    ncdu
    qdirstat
    pynitrokey
    virtualgl
    libva-utils
    ffmpeg
    #lact
    podman-compose
    vulkan-tools
    nvtop
    fd
    gnupg
    sbctl
  ];
  fonts = {
    packages = [
      pkgs.nerd-fonts.fira-code
      pkgs.nerd-fonts.terminess-ttf
    ];
    enableDefaultPackages = true;
    enableGhostscriptFonts = true;
  };
  modules.desktopAudio.enable = true;

  nixpkgs.config.allowUnfreePredicate = pkg:
    builtins.elem (lib.getName pkg) [
      "steam"
      "steam-unwrapped"
      "unrar"
      "nrf-udev"
    ];
  nixpkgs.overlays = [
    (final: prev: {
      inherit (inputs.bcachefs-1-40-x.legacyPackages.${prev.stdenv.hostPlatform.system}) bcachefs-tools;
      #linuxKernel.packages.linux_7_3.bcachefs = inputs.bcachefs-1-40-x.legacyPackages.${prev.stdenv.hostPlatform.system}.linuxKernel.packages.linux_7_3.bcachefs;
    })
  ];

  programs = {
    fuse.enable = true;
    fuse.userAllowOther = true;
    steam.enable = true;
    gnupg.agent.enable = true;
    virt-manager.enable = true;
    firejail.enable = true;
    appimage = {
      enable = true;
      binfmt = true;
    };
    yazi.enable = true;
  };
  networking = {
    hostName = "laptop-nix";
    networkmanager.enable = true;
    networkmanager.plugins = with pkgs; [
      networkmanager-openvpn
      networkmanager-openconnect
    ];
    firewall.allowedUDPPorts = [51820];
    wireguard = {
      # wireguard conf needs to be imperative for gui
      # due to deactivating the connection once its gone
      enable = true;
    };
  };

  virtualisation = {
    podman.enable = true;
  };

  zramSwap.enable = true;

  boot = {
    tmp.cleanOnBoot = true;
    lanzaboote = {
      enable = true;
      pkiBundle = "/var/lib/sbctl";
    };
    loader = {
      systemd-boot.enable = lib.mkForce false;
      systemd-boot.configurationLimit = 5;
      efi.canTouchEfiVariables = true;
      timeout = 10;
    };
    kernelPackages = pkgs.linuxPackages_7_3;
    supportedFilesystems = ["bcachefs"];

    initrd = {
      systemd.emergencyAccess = true;
    };
  };
  nixpkgs.config.permittedInsecurePackages = [
  ];

  services = {
    udev.packages = [
      pkgs.nitrokey-udev-rules
      pkgs.nrf-udev
    ];
    desktopManager.plasma6.enable = true;
    displayManager = {
      defaultSession = "plasma";
      plasma-login-manager.enable = true;
    };
    xserver.enable = false;
    printing.enable = true;
    openssh.enable = true;
    fstrim.enable = true;
    fwupd.enable = true;
    wg-netmanager.enable = true;
    yggdrasil.enable = false;
  };

  security.tpm2.enable = true;

  users.users.a4blue.extraGroups = ["dialout"];

  home-manager.users = {
    a4blue = {
      imports = [
        inputs.plasma-manager.homeModules.plasma-manager
        inputs.proton-manager.homeModules.proton-manager
        ./../../configs/home-manager/a4blue
        ../desktop/configs/home-manager/plasma.nix
      ];
      home.packages = with pkgs; [
      ];
      modules = {
        #impermanenceExtra = {
        #  enabled = true;
        #  defaultPath = "/nix/persistent/home/a4blue";
        #};
        gaming.enable = true;
        graphicalApps.enable = true;
      };
      protonManager.Proton-Manager-GE-Proton-Latest = true;
      # Enable GUI Programs
      programs = {
        firefox.enable = true;
        ghostty.enable = true;
        zed-editor.enable = true;
        ssh.enable = true;
      };
    };
  };
  home-manager.backupFileExtension = "hm-backup";

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };
    amdgpu = {
      opencl.enable = true;
      overdrive.enable = true;
      initrd.enable = true;
    };
    xpadneo.enable = true;
    bluetooth.enable = true;
    sane.enable = true;
  };

  #systemd.packages = with pkgs; [lact];
  #systemd.services.lactd.wantedBy = ["multi-user.target"];

  security.rtkit.enable = true;
  services.earlyoom.enable = true;
  services.earlyoom.enableNotifications = true;
}
