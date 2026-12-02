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
    ../../modules/home-manager/ssh.nix
    ../../modules/home-manager/sops.nix

  ];

  home.stateVersion = "26.05";

}
