{
  config,
  ...
}:
with config; {
  imports = [
    ./impermanence-extra.nix
  ];
}
