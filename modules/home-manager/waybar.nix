{
  osConfig,
  lib,
  config,
  pkgs,
  ...
}:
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

        bluetooth = {
          format = "";
          format-disabled = "󰂲";
          format-off = "󰂲";
          format-connected = " {device_alias}";
          format-connected-battery = " {device_alias} {device_battery_percentage}%";
          tooltip-format = "{controller_alias}";
          tooltip-format-connected = "{device_enumerate}";
          tooltip-format-enumerate-connected = "{device_alias}";
          on-click = "overskride";
        };

        pulseaudio = {
          format = "{icon} {volume}%";
          format-muted = "󰝟";

          format-icons.default = [
            ""
            ""
            ""
          ];

          on-click = "${pkgs.ghostty}/bin/ghostty -e ${pkgs.wiremix}/bin/wiremix";

          scroll-step = 5;
        };
      };
    };
  };
}
