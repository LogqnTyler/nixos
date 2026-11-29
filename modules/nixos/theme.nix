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
    image = ../../.Wallpapers/Dim_waneella.gif; # relative to this file; must be git-tracked
    polarity = "dark";
    # fonts, cursor, opacity, targets.*, etc.
    fonts.monospace = {
      package = pkgs.nerd-fonts.jetbrains-mono;
      name = "JetBrainsMono Nerd Font Mono";
    };

  };

  programs.dconf.enable = true;

  home-manager.users.logan = {
    dconf.settings."org/gnome/desktop/interface".color-scheme = lib.mkDefault "prefer-dark";
    xdg.dataFile."theme-mode".text = "dark";

    specialisation.light.configuration = { config, ... }: {
      stylix.polarity = lib.mkForce "light";
      stylix.base16Scheme = lib.mkForce config.stylix.generated.palette;
      dconf.settings."org/gnome/desktop/interface".color-scheme = lib.mkForce "prefer-light";
      xdg.dataFile."theme-mode".text = lib.mkForce "light";
    };

    stylix.targets = {
      waybar = {
        font = "monospace";
        enableLeftBackColors = true;
      };
      kde.enable = false;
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

}
