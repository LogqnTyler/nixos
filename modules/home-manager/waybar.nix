{ osConfig, lib, ... }:
{
  config = lib.mkIf osConfig.useCustomDesktop {
    programs.waybar.enable = true;
    systemd.enable = true; # lets HM activation restart it on theme switch

  };
}
