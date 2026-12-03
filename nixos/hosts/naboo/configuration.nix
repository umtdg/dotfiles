{ ... }:
let
  user = "ahsoka";
in
{
  imports = [
    ./hardware-configuration.nix
    ../../modules
  ];

  _module.args = {
    inherit user;
    dotfiles = "/home/${user}/dotfiles";
  };

  networking.hostName = "naboo";

  system.stateVersion = "26.05";
}

# vim: ai et sw=2 ts=2 sts=2
