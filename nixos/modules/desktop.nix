{ pkgs, ... }:
{
  fonts.packages = with pkgs; [
    noto-fonts
    nerd-fonts.iosevka
    meslo-lgs-nf
  ];

  environment.systemPackages = with pkgs; [
    xdg-user-dirs
  ];
}

# vim: ai et sw=2 ts=2 sts=2
