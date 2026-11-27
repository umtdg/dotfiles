{ pkgs, ... }:
{
  programs.zsh = {
    enable = true;

    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    ohMyZsh = {
      enable = true;
      plugins = [ "git" ];
    };

    promptInit = ''
      source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
    '';
  };

  users.users.ahsoka.shell = pkgs.zsh;

  environment.systemPackages = with pkgs; [
    alacritty
    fzf
    tmux
  ];
}

# vim: ai et sw=2 ts=2 sts=2
