{ pkgs, ... }:
{
  fonts.packages = with pkgs; [
    noto-fonts
    nerd-fonts.iosevka
    meslo-lgs-nf
  ];

  environment = {
    systemPackages = with pkgs; [
      xdg-user-dirs
    ];

    etc."sway/config.d/10-nix.conf".text = ''
      exec ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1

      # opacity
      exec ${pkgs.sway-contrib.inactive-windows-transparency}/bin/inactive-windows-transparency.py -o 0.9 -f 1.0 -g
    '';
  };

  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [
      alacritty
      dunst
      rofi
      swaybg
      swayidle
      swaylock
      waybar
    ];
  };

  security.polkit.enable = true;

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
  };
}

# vim: ai et sw=2 ts=2 sts=2
