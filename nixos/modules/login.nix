{ pkgs, lib, dotfiles, ... }:
let
  background = /. + "${dotfiles}/wallpaper/.local/share/backgrounds/background";

  theme = pkgs.sddm-astronaut.override (
    lib.optionalAttrs (builtins.pathExists background) {
      themeConfig.Background = "${background}";
    }
  );
in
{
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "sddm-astronaut-theme";
    extraPackages = [ theme ];
  };

  security.pam.services.sddm.enableGnomeKeyring = true;

  environment.systemPackages = [ theme ];
}

# vim: ai et sw=2 ts=2 sts=2
