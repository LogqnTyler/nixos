{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  imports = [
    inputs.sops-nix.homeManagerModules.sops
    ../../modules/home-manager/agents.nix
    ../../modules/home-manager/github.nix
    ../../modules/home-manager/tmux.nix
    ../../modules/home-manager/ssh.nix
    ../../modules/home-manager/sops.nix

  ];

  home.stateVersion = "26.05";

}
