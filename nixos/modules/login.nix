{ pkgs, lib, ... }:
let
  wallpaper = /home/ahsoka/dotfiles/wallpaper/.local/share/backgrounds/background;

  sugarCandy = pkgs.stdenvNoCC.mkDerivation {
    pname = "sddm-sugar-candy";
    version = "git";
    src = pkgs.fetchFromGitLab {
      owner = "Matt.Jolly";
      repo = "sddm-eucalyptus-drop";
      rev = "0b82ca465b7dac6d7ff15ebaf1b2f26daba5d126";
      hash = "sha256-SUOqcK7fGb5OnWmB4Wenqr9PPiagYUoEHjLd5CM6fyk=";
    };
    dontBuild = true;
    installPhase = ''
      dir=$out/share/sddm/themes/sugar-candy
      mkdir -p $dir
      cp -r . $dir
      cp ${wallpaper} $dir/Backgrounds/Background.png
      sed -i 's|^Background=.*|Background="Backgrounds/Background.png"|' $dir/theme.conf
    '';
  };
in
{
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    theme = "sugar-candy";
    extraPackages = with pkgs.kdePackages; [
      qtsvg
      qt5compat
      qtdeclarative
    ];
  };

  security.pam.services.sddm.enableGnomeKeyring = true;

  environment.systemPackages = [
    sugarCandy
  ];
}

# vim: ai et sw=2 ts=2 sts=2
