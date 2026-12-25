{
  config,
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ./system-packages.nix
  ];
  hardware.enableRedistributableFirmware = true;

  system.stateVersion = "27.05";
  sops.secrets.githubPat = {mode = "0777";};

  programs = {
    starship.enable = true;
    direnv.enable = true;
  };

  nix = {
    package = pkgs.nixVersions.latest;
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    settings = {
      experimental-features = ["nix-command" "flakes"];
      auto-optimise-store = false;
      extra-substituters = [
        # TODO enable later
        #"http://ncps.homelab.internal:8501"
        "https://nix-community.cachix.org"
        "https://devenv.cachix.org"
      ];
      trusted-public-keys = [
        "ncps.homelab.internal:8j2IwS6XdP3mpY8JoLVl8TCClJv1bllrNfGQP4B2kyI="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
      ];
      connect-timeout = 30;
      download-attempts = 1;
      max-jobs = 2;
      download-buffer-size = 524288000;
    };
    extraOptions = ''
      !include ${config.sops.secrets.githubPat.path}
    '';
    nixPath = ["nixpkgs=${inputs.nixpkgs}"];
  };

  sops = {
    defaultSopsFile = ./../../secrets/secrets.yaml;
    age.sshKeyPaths = ["/nix/secret/initrd/ssh_host_ed25519_key"];
    secrets.a4blueEasyHashedPassword.neededForUsers = true;
  };

  security.pam.loginLimits = [
    {
      domain = "*";
      type = "-";
      item = "nofile";
      value = -1;
    }
    {
      domain = "a4blue";
      type = "-";
      item = "nofile";
      value = -1;
    }
    {
      domain = "@users";
      type = "-";
      item = "nofile";
      value = -1;
    }
  ];

  systemd.settings.Manager = {
    DefaultLimitNOFILE = 524288;
  };

  services = {
    orca.enable = false;
    envfs = {
      enable = true;
      extraFallbackPathCommands = ''
        ln -s ${pkgs.bash}/bin/bash $out/bash
      '';
    };
  };

  users = {
    mutableUsers = false;
    users.a4blue = {
      isNormalUser = true;
      description = "Alexander Ratajczak";
      extraGroups = ["networkmanager" "wheel"];
      openssh.authorizedKeys.keys = [
        # Termux Pixel7Pro
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIPMp9XziaH6mX61Ns1PH7/LrO0Xtl60IuHpuHn5R/o+ a4blue@conduit"
        # Nitrokey
        "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIPFRV7ZJOgn9N5DBl4b+NwjTWNXJURDBd761JGB8ZZm+AAAABHNzaDo="
        "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAINQzo89EsYmlmVZSJrsPWUapwQofmpDbjYAMTE1E7N6AAAAAC3NzaDpIb21lTmV0 ssh:HomeNet"
        # Nitrokey Backup
        "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIFe4fmeT6W1f3+YBrRlR5DBjQ1Xo0WNi6j+ptstlXGO5AAAAD3NzaDpIb21lTmV0LUJhaw== ssh:HomeNet-Bak"
        # TPM Laptop
        "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBN7uLNzzZkEZp5jWncbdzIebQ6AtiD8dCnmXDChHj20beBMYAw/ZGdxYWelYoiyerRNntj2URr+9cKSBTRwRH0k="
        # TPM Desktop
        "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBOMhC46YdctMSYzjGOfyMXLGkBPW3JD6TnddF5vkNy2eVu1PO0v7l2UhDHmb/W71kGmLIbQcXH9sDUK/GhsPArQ="
      ];
      hashedPasswordFile = config.sops.secrets.a4blueEasyHashedPassword.path;
      uid = 1000;
      linger = false;
      subUidRanges = [
        {
          startUid = 100000;
          count = 65536;
        }
      ];
      subGidRanges = [
        {
          startGid = 100000;
          count = 65536;
        }
      ];
    };
    users.root = {
      name = "root";
      isSystemUser = true;
      hashedPasswordFile = config.sops.secrets.a4blueEasyHashedPassword.path;
    };
  };
}
