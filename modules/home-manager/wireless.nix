{ pkgs, ... }:
{
  home.packages = with pkgs; [
    overskride
  ];
  programs.wiremix.enable = true;
}
