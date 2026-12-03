{ ... }:
let
  user = "umtdg";
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules
    ../../modules/vm.nix
  ];

  _module.args = {
    inherit user;
    dotfiles = "/home/${user}/dotfiles";
  };

  networking.hostName = "nixvm";

  system.stateVersion = "26.05";
}

# vim: ai et sw=2 ts=2 sts=2
