{ pkgs, ... }:
{
  programs.nix-ld.enable = true;

  programs.java = {
    enable = true;
    package = pkgs.jdk21;
  };

  environment.variables = {
    JDK11_HOME = "${pkgs.jdk11.home}";
    JDK21_HOME = "${pkgs.jdk21.home}";
  };

  environment.systemPackages = with pkgs; [
    autoconf
    automake
    binutils
    bison
    cmake
    flex
    gcc
    gdb
    gnumake
    lazygit
    neovim
    nodejs
    opencode
    patch
    pkg-config
    python3
    rustup
    tree-sitter
  ];
}

# vim: ai et sw=2 ts=2 sts=2
