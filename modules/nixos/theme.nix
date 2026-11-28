{
  lib,
  config,
  pkgs,
  ...
}:
let
  hm = config.home-manager.users.logan.home.activationPackage;
in
{
  stylix = {
    enable = true;
    image = ../../wallpapers/wall.png; # relative to this file; must be git-tracked
    polarity = "dark";
    # fonts, cursor, opacity, targets.*, etc.
  };

  programs.dconf.enable = true;

  home-manager.users.logan = {
    dconf.settings."org/gnome/desktop/interface".color-scheme = lib.mkDefault "prefer-dark";
    xdg.dataFile."theme-mode".text = "dark";

    specialisation.light.configuration = {
      stylix.polarity = lib.mkForce "light";
      dconf.settings."org/gnome/desktop/interface".color-scheme = lib.mkForce "prefer-light";
      xdg.dataFile."theme-mode".text = lib.mkForce "light";
    };
  };

  environment.systemPackages = [
    (pkgs.writeShellScriptBin "theme-toggle" ''
      if [ "$(cat ~/.local/share/theme-mode 2>/dev/null)" = light ]; then
        exec ${hm}/activate
      else
        exec ${hm}/specialisation/light/activate
      fi
    '')
  ];

  stylix.targets.waybar = {
    font = "sansSerif";
    enableLeftBackColors = true;
  };
}
