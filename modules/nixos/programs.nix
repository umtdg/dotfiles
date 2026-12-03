{ pkgs, lib, ... }:
let
  nmAliases = {
    nmc = "nmcli c";
    nml = "nmcli c show";
    nms = "nmcli -c yes -f in-use,bssid,ssid,bars,security,chan,rate d wifi l --rescan yes";
    nmccon = "nmcli -a d wifi c";
    nmcup = "nmcli c up";
    nmcdown = "nmcli c down";
    nmcdel = "nmcli c delete";
  };

  alacrittyFontFamily = "Iosevka Nerd Font";
in
{
  zsh.shellAliases = nmAliases;
  bash.shellAliases = nmAliases;

  alacritty.settings.font = {
    size = 12;
    normal = {
      family = alacrittyFontFamily;
      style = "Regular";
    };
    italic = {
      family = alacrittyFontFamily;
      style = "Italic";
    };
    bold = {
      family = alacrittyFontFamily;
      style = "Bold";
    };
  };
}
