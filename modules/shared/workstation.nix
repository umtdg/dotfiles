{ ... }:
let
  mkSshConfigPubkey = { host }: {
    User = "git";
    IdentitiesOnly = true;
    IdentityFile = "~/.ssh/id_${host}.pub";
  };
in
{
  home.file.".config/alacritty/tokyonight_night.toml".source =
    ./config/alacritty/tokyonight_night.toml;

  programs = {
    alacritty = {
      enable = true;
      settings = {
        general = {
          import = [
            "~/.config/alacritty/tokyonight_night.toml"
          ];
          live_config_reload = true;
        };

        env.TERM = "xterm-256color";

        window = {
          dynamic_title = true;
          padding = {
            x = 5;
            y = 5;
          };
        };
      };
    };
  };

  git.signing = {
    key = "7ACF523C6B63264D!";
    signByDefault = true;
  };

  zsh.initContent = ''
    export GPG_TTY="$(tty)"
  '';

  bash.initExtra = ''
    export GPG_TTY="$(tty)"
  '';

  ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "github.com" = mkSshConfigPubkey "github";
      "gitlab.com" = mkSshConfigPubkey "gitlab";
      "gitlab.archlinux.org" = mkSshConfigPubkey "arch_gitlab";
      "aur.archlinux.org" = mkSshConfigPubkey "arch_aur";
      "hf.co" = mkSshConfigPubkey "huggingface";
    };
  };
}
