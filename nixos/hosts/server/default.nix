{
  config,
  pkgs,
  lib,
  ...
}:
with lib;
with lib.zenyte; {
  imports = [
    ./server.nix
    ./hardware.nix
  ];
}
