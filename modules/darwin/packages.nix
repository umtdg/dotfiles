{ pkgs }:

with pkgs;
[
  # General Packages
  dockutil
  iosevka
  noto-fonts
  noto-fonts-color-emoji
  openssh
  proton-pass-cli

  btop
  # coreutils
  curl
  fd
  ffmpeg
  gnupg
  jq
  ripgrep
  wget

  # Development
  clang-tools
  claude-code
  cmake
  gh
  git-lfs
  google-cloud-sdk
  jdk21_headless
  lima
  ninja
  nixfmt
  opencode
  pnpm
  qemu
  rustup
  uv
  watchman
  xorriso
  zig
  zls

  # Terminal
  alacritty
]
