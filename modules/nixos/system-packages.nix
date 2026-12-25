{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    vim
    wget
    git
    git-extras
    git-lfs
    home-manager
    nano
    efibootmgr
    gptfdisk
    curl
    sops
    parted
    util-linux
    nvd
    strace
    perl
    rsync
    just
    fzf
    zoxide
    wl-clipboard
    wl-clipboard-x11
    nix-tree
    pciutils
    nix-inspect
    dust
    unrar-free
    ntfs3g
    # TODO
    #unar
    p7zip
    keyutils
    usbutils
    inetutils
    eza
    fd
    # TODO
    #mnamer2
    curlFull
    bat
    # TODO
    #devenv
  ];
}
