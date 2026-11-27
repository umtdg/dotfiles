{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [ gh ];
}

# vim: ai et sw=2 ts=2 sts=2
