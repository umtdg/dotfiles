{ pkgs }:
with pkgs;
[
  # General
  btop
  curl
  fd
  ffmpeg
  gnupg
  jq
  ripgrep
  wget

  # Development
  ccache
  fzf
  lazygit
  neovim
  nodejs_24
  python3
  tree-sitter

  # Terminal
  tmux
  zsh-powerlevel10k
]
