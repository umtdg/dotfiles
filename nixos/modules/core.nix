{ pkgs, user, ... }:
{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    auto-optimise-store = true;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nixpkgs.config.allowUnfree = true;

  time.timeZone = "Europe/Istanbul";
  i18n.defaultLocale = "en_US.UTF-8";

  networking.networkmanager.enable = true;

  users.users.${user} = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };

  systemd.user.tmpfiles.rules = map (d: "d %h/${d} 0755 - - -") [
    "Documents"
    "Downloads"
    "Pictures"
  ];

  environment.sessionVariables = {
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_CACHE_HOME = "$HOME/.cache";
    XDG_DATA_HOME = "$HOME/.local/share";
    XDG_STATE_HOME = "$HOME/.local/state";
  };

  environment.systemPackages = with pkgs; [
    _7zz
    btop
    calc
    ccache
    curl
    fd
    ffmpeg
    file
    git
    gnupg
    gum
    jq
    ntfs3g
    pciutils
    psmisc
    ripgrep
    rsync
    stow
    unzip
    usbutils
    vim
    wget
    zip
  ];

  programs.ccache.enable = true;

  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
    settings = {
      default-cache-ttl = 600;
      max-cache-ttl = 7200;
    };
  };

  services.openssh.enable = true;
}

# vim: ai et sw=2 ts=2 sts=2
