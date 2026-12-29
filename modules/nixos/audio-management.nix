{ config, lib, pkgs, ... }:
let
  picker = pkgs.writeShellApplication {
    name = "audio-output";
    runtimeInputs = with pkgs; [ pulseaudio jq fuzzel ];
    text = ''
      sinks=$(pactl --format=json list sinks)
      current=$(pactl get-default-sink)
      rows=$(jq -r --arg current "$current" '
        .[] |
        (if .name == $current then "● " else "  " end) +
        (if .name | startswith("bluez_output.") then "󰋋 "
         elif .name | contains("hdmi") then "󰍹 "
         else "󰓃 " end) +
        (.description | gsub("[\r\n]"; " ")) + "   " +
        (if .mute then "Muted" else (.volume | map(.value_percent) | first // "—") end)
      ' <<< "$sinks")
      [[ -n "$rows" ]] || exit 0
      index=$(fuzzel --dmenu --index --prompt="Audio Output > " <<< "$rows") || exit 0
      [[ "$index" =~ ^[0-9]+$ ]] || exit 0
      target=$(jq -er --argjson i "$index" '.[$i].name' <<< "$sinks")
      pactl set-default-sink "$target"
    '';
  };

  bindings = pkgs.writeText "audio-management.kdl" ''
    binds {
        Mod+A hotkey-overlay-title="Select audio output" { spawn "${lib.getExe picker}"; }
    }
  '';
in
{
  options.audioManagement.enable = lib.mkEnableOption "Bluetooth audio switching and a Fuzzel output picker";

  config = lib.mkIf config.audioManagement.enable {
    services.pipewire.wireplumber = {
      enable = true;
      extraConfig."90-audio-management" = {
        "wireplumber.settings" = {
          "linking.follow-default-target" = true;
          "node.stream.restore-target" = false;
        };
        "wireplumber.components" = [
          {
            name = "audio-management.lua";
            type = "script/lua";
            provides = "custom.audio-management";
          }
        ];
        "wireplumber.profiles".main."custom.audio-management" = "required";
      };

      # Only react to Bluetooth changes so manual selections stick between events.
      extraScripts."audio-management.lua" = ''
        SimpleEventHook {
          name = "audio-management/prefer-bluetooth",
          interests = {
            EventInterest {
              Constraint { "event.type", "c", "node-added", "node-removed" },
              Constraint { "media.class", "=", "Audio/Sink" },
              Constraint { "node.name", "#", "bluez_output.*" },
            },
          },
          execute = function (event)
            local manager = event:get_source ():call ("get-object-manager", "metadata")
            local metadata = manager:lookup { Constraint { "metadata.name", "=", "default" } }
            if not metadata then return end
            local name = event:get_subject ().properties ["node.name"]
            if event:get_properties ()["event.type"] == "node-removed" then
              local current = metadata:find (0, "default.configured.audio.sink")
              if not current or Json.Raw (current):parse ().name ~= name then return end
              local nodes = event:get_source ():call ("get-object-manager", "node")
              local speakers = nodes:lookup {
                Constraint { "media.class", "=", "Audio/Sink" },
                Constraint { "node.name", "#", "alsa_output.pci-*.analog-stereo" },
              }
              if not speakers then return end
              name = speakers.properties ["node.name"]
            end
            metadata:set (0, "default.configured.audio.sink", "Spa:String:JSON",
              Json.Object { name = name }:to_string ())
          end
        }:register ()
      '';
    };

    home-manager.users.logan.xdg.configFile."niri/config.kdl".text =
      lib.mkIf config.useNiri (lib.mkAfter ''
        include "${bindings}"
      '');
  };
}
