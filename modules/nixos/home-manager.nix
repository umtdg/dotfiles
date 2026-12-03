{
  pkgs,
  lib,
  user,
  osConfig,
  ...
}:
{
  imports = [
    ../shared/home-manager.nix
    ../shared/workstation.nix
    ./files.nix
  ];

  home = {
    username = user;
    homeDirectory = "/home/${user}";
    packages = pkgs.callPackage ./packages.nix { };
    sessionPath = [ "$HOME/bin" ];
    stateVersion = osConfig.system.stateVersion;
  };

  programs = import ./programs.nix { inherit pkgs lib; };
}
