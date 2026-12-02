{ pkgs, ... }:
{
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };

  hardware.bluetooth.enable = true;

  services.udev.packages = with pkgs; [ headsetcontrol ];

  environment.systemPackages = with pkgs; [
    alsa-utils
    bluetui
    calf
    easyeffects
    headsetcontrol
    lsp-plugins
    pavucontrol
    zam-plugins
  ];
}
