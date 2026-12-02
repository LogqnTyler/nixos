{
  config,
  pkgs,
  lib,
  ...
}:

{
  imports = [
    ../../modules/home-manager/agents.nix
    ../../modules/home-manager/github.nix
    ../../modules/home-manager/tmux.nix

  ];

  home.stateVersion = "26.05";

}
