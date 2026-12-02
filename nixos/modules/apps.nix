{ pkgs, ... }:
{
  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    chromium
    proton-pass
    proton-pass-cli
    proton-vpn
    protonmail-bridge
    protonmail-bridge-gui
    signal-desktop
    spotify
    thunderbird
    vlc
  ];
}

# vim: ai et sw=2 ts=2 sts=2
