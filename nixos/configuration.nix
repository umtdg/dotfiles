{ pkgs, ... }:
{
  imports = [
    ./hardware-configuration.nix

    ./modules/boot.nix
    ./modules/core.nix
    ./modules/shell.nix
    ./modules/login.nix
    ./modules/desktop.nix
    ./modules/audio.nix
    ./modules/dev.nix
    ./modules/apps.nix

    ./modules/vm.nix
  ];

  _module.args = {
    user = "umtdg";
    dotfiles = "/home/umtdg/dotfiles";
  };

  system.stateVersion = "26.05";
}

# vim: ai et sw=2 ts=2 sts=2
