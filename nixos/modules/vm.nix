{ pkgs, ... }:
{
  environment.sessionVariables.WLR_NO_HARDWARE_CURSORS = "1";
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;
  services.openssh.enable = true;

  environment.systemPackages = with pkgs; [ gh ];
}

# vim: ai et sw=2 ts=2 sts=2
