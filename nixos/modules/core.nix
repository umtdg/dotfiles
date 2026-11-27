{ pkgs, ... }:
{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos";

  time.timeZone = "Europe/Istanbul";

  users.users.ahsoka = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
  };

  environment.systemPackages = with pkgs; [
    ccache
    git
    gnupg
    stow
    vim
  ];

  services.openssh.enable = true;

  programs.ccache.enable = true;
}

# vim: ai et sw=2 ts=2 sts=2
