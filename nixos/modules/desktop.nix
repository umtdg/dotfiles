{ pkgs, lib, ... }:
{
  fonts.packages = with pkgs; [
    noto-fonts
    nerd-fonts.iosevka
    meslo-lgs-nf
  ];

  environment = {
    systemPackages = with pkgs; [
      gsettings-desktop-schemas
      kdePackages.breeze
      kdePackages.breeze-gtk
      kdePackages.breeze-icons
      libsForQt5.qt5ct
      qt6Packages.qt6ct
      thunar
      xdg-user-dirs
    ];

    pathsToLink = [
      "/share/qt5ct"
      "/share/qt6ct"
      "/share/themes"
    ];

    sessionVariables = {
      ELECTRON_OZONE_PLATFORM_HINT = "wayland";
      QT_QPA_PLATFORM = "wayland";
      QT_QPA_PLATFORMTHEME = "qt6ct";
    };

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

  programs.dconf = {
    enable = true;
    profiles.user.databases = [{
      settings."org/gnome/desktop/interface" = {
        gtk-theme = "Breeze-Dark";
        icon-theme = "breeze-dark";
        cursor-theme = "breeze_cursors";
        cursor-size = lib.gvariant.mkInt32 24;
        font-name = "Noto Sans 10";
        color-scheme = "prefer-dark";
      };
    }];
  };

  security.polkit.enable = true;

  qt.enable = true;

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
  };
}

# vim: ai et sw=2 ts=2 sts=2
