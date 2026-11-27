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

  services.openssh.enable = true;

  environment.systemPackages = with pkgs; [
    vim
    git
    stow
    gnupg
  ];
}

# vim: ai et sw=2 ts=2 sts=2
