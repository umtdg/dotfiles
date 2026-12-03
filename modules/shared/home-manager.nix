{ pkgs, lib, ... }:

{
  home.file = import ./files.nix { };

  home.packages = pkgs.callPackage ./packages.nix { };

  programs = import ./programs.nix { inherit pkgs lib; };
}
