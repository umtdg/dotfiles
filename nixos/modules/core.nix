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

  systemd.user.tmpfiles.rules = map (d: "d %h/${d} 0755 - - -") [
    "Documents"
    "Downloads"
    "Picutres"
  ];

  # Packages
  environment.systemPackages = with pkgs; [
    ccache
    git
    gnupg
    stow
    vim
  ];

  # Services
  services.openssh.enable = true;

  services.dbus.packages = with pkgs; [ gcr ];

  # Programs
  programs.ccache.enable = true;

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
