{ pkgs, user, ... }:
{
  users.users.${user}.shell = pkgs.zsh;

  environment.systemPackages = with pkgs; [
    fzf
    tmux
    gnupg
    zsh-powerlevel10k
  ];

  services.gnome.gcr-ssh-agent.enable = false;

  programs.zsh = {
    enable = true;

    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    ohMyZsh = {
      enable = true;
      plugins = [
        "git"
        "fzf"
      ];
    };

    promptInit = ''
      source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
    '';
  };

  programs.ssh.startAgent = true;

  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
    settings = {
      default-cache-ttl = 600;
      max-cache-ttl = 7200;
    };
  };
}

# vim: ai et sw=2 ts=2 sts=2
