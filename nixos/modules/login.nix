{ pkgs, ... }:
let
  wallpaper = /home/ahsoka/dotfiles/wallpaper/.local/share/backgrounds/background.png;

  sugarCandy = pkgs.stdenvNoCC.mkDerivation {
    pname = "sddm-sugar-candy";
    version = "git";
    src = {
      owner = "Kangie";
      repo = "sddm-sugar-candy";
      rev = "d31dbf58286ecdcd3a490cd0c9d9ba2f15c26920";
      hash = lib.fakeHash;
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
    extraPackages = with pkgs.libsForQt5.qt5; [
      qtgraphicaleffects
      qtquickcontrols2
      qtsvg
    ];
  };

  security.pam.services.sddm.enableGnomeKeryring = true;

  environment.systemPackages = [
    sugarCandy
  ];
}

# vim: ai et sw=2 ts=2 sts=2
