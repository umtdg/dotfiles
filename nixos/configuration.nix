{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ./modules/core.nix
    ./modules/shell.nix
    ./modules/desktop.nix
    ./modules/dev.nix
    ./modules/login.nix
  ];

  system.stateVersion = "26.05";
}

# vim: ai et sw=2 ts=2 sts=2
