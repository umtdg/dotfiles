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

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [
      alacritty
      swaybg
      swayidle
      swaylock
      waybar
    ];
  };

  security.polkit.enable = true;
}

# vim: ai et sw=2 ts=2 sts=2
