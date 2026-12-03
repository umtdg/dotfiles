{ pkgs, ... }:

let
  user = "umtdg";
in
{
  imports = [
    ./dock
  ];

  users.users.${user} = {
    name = "${user}";
    home = "/Users/${user}";
    isHidden = false;
    shell = pkgs.zsh;
  };

  homebrew = {
    enable = true;
    casks = pkgs.callPackage ./casks.nix { };
  };

  home-manager = {
    useGlobalPkgs = true;
    backupFileExtension = "hm-bak";
    users.${user} =
      {
        pkgs,
        config,
        lib,
        ...
      }:
      {
        imports = [
          ../shared/home-manager.nix
          ../shared/workstation.nix
        ];

        home = {
          enableNixpkgsReleaseCheck = false;
          packages = pkgs.callPackage ./packages.nix { };
          file = import ./files.nix { inherit user config pkgs; };
          stateVersion = "25.11";
          sessionVariables = {
            QEMU_EFI_AARCH64 = "${pkgs.qemu}/share/qemu/edk2-aarch64-code.fd";
          };
        };

        programs = import ./programs.nix { inherit pkgs lib; };

        manual.manpages.enable = false;
      };
  };

  # Fully declarative dock using the latest from Nix Store
  local.dock = {
    enable = true;
    username = user;
    entries = [
      { path = "~/Applications/Home Manager Apps/Alacritty.app"; }
      { path = "/Applications/Firefox.app"; }
      { path = "/Applications/Spotify.app"; }
      { path = "/Applications/WhatsApp.app"; }
      { path = "/Applications/Signal.app"; }
      { path = "/Applications/Thunderbird.app/"; }
      { path = "/Applications/Proton Pass.app/"; }
    ];
  };
}
