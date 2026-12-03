{ pkgs, ... }:
let
  ccacheConfig =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "Library/Preferences/ccache/ccache.conf"
    else
      ".config/ccache/ccache.conf";

  opencodeConfig = ".config/opencode";
in
{
  ${ccacheConfig}.source = ./config/ccache/ccache.conf;
  ".config/tmux/tokyonight-night.conf".source = ./config/tmux/tokyonight-night.conf;
  ".zsh/functions/incognito".source = ./config/zsh/functions/incognito;

  "${opencodeConfig}/.gitignore".source = ./config/opencode/.gitignore;
  "${opencodeConfig}/package-lock.json".source = ./config/opencode/package-lock.json;
  "${opencodeConfig}/opencode.jsonc".source = ./config/opencode/opencode.jsonc;
  "${opencodeConfig}/command/commit.md".source = ./config/opencode/command/commit.md;
  "${opencodeConfig}/command/learn.md".source = ./config/opencode/command/learn.md;
  "${opencodeConfig}/command/rmslop.md".source = ./config/opencode/command/rmslop.md;
}
