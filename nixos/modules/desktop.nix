{ pkgs, lib, ... }:
{
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [
      alacritty
      copyq
      dunst
      feh
      grim
      libnotify
      playerctl
      pulseaudio
      rofi
      slurp
      swaybg
      swayidle
      swaylock
      waybar
      wayfreeze
      wl-clipboard
      xdg-user-dirs
    ];
  };

  environment.etc."sway/config.d/10-nix.conf".text = ''
    exec ${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1

    # opacity
    exec ${pkgs.sway-contrib.inactive-windows-transparency}/bin/inactive-windows-transparency.py -o 0.9 -f 1.0 -g
  '';

  security.polkit.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;
  services.gnome.gnome-keyring.enable = true;

  qt.enable = true;
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
  };

  environment.pathsToLink = [
    "/share/qt5ct"
    "/share/qt6ct"
  ];

  environment.sessionVariables = {
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
    NIXOS_OZONE_WL = "1";
    QT_QPA_PLATFORM = "wayland";
    QT_QPA_PLATFORMTHEME = "qt6ct";
  };

  programs.dconf = {
    enable = true;
    profiles.user.databases = [
      {
        settings."org/gnome/desktop/interface" = {
          gtk-theme = "Breeze-Dark";
          color-scheme = "prefer-dark";
        };
      }
    ];
  };

  fonts.packages = with pkgs; [
    noto-fonts
    nerd-fonts.iosevka
    meslo-lgs-nf
    nerd-fonts.mononoki
    font-awesome
    roboto
  ];

  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
  };
  services.gvfs.enable = true;
  services.tumbler.enable = true;

  environment.systemPackages = with pkgs; [
    kdePackages.breeze
    kdePackages.breeze-gtk
    kdePackages.breeze-icons
    kdePackages.breeze.qt5
    libsForQt5.qt5ct
    qt6Packages.qt6ct
  ];
}

# vim: ai et sw=2 ts=2 sts=2
