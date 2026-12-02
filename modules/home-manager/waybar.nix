{ osConfig, lib, ... }:
{
  config = lib.mkIf osConfig.useCustomDesktop {
    programs.waybar = {
      enable = true;
      systemd.enable = true; # lets HM activation restart it on theme switch

      settings.main = {

        modules-center = [
          "clock"
        ];

        clock = {
          format = "{:%a %b %d  %H:%M}"; # e.g. "Sun Nov 29  09:59"
          interval = 60; # use 1 if you add %S
          tooltip-format = "<tt>{calendar}</tt>";
          # timezone = "America/New_York";     # optional; defaults to system tz
        };

        modules-right = [
          "bluetooth"
          "pulseaudio"
          "network"
          "power-profiles-daemon"
          "battery"
        ];

        modules-left = [
          "niri/workspaces"
        ];
      };
    };
  };
}
