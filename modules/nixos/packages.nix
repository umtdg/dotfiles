{ pkgs }:
with pkgs;
[
  # General
  _7zz
  calc
  gum

  # Sway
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

  # Theme
  kdePackages.breeze
  kdePackages.breeze-gtk
  kdePackages.breeze-icons
  kdePackages.breeze.qt5
  papirus-icon-theme

  # Applications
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

  # Development
  autoconf
  automake
  binutils
  bison
  claude-code
  cmake
  flex
  gcc
  gdb
  gnumake
  opencode
  patch
  pkg-config
  rustup
]
