{ config, lib, ... }:
{
  config = lib.mkIf config.useCustomDesktop {
    programs.waybar.enable = true;
    systemd.enable = true; # lets HM activation restart it on theme switch

  };
}
