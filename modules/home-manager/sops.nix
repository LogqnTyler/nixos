{ config, ... }: {
  #
  #If a service that depends on sops-nix fails and restarts, systemd
  # reactivates sops-nix, which creates a new generation of secrets and
  # updates their symlinks to point to the new files.
  #
  # This causes problems when exposing secrets to a sandboxed agent
  # since nono resolves symlinks when the sandbox starts. When sops-nix
  # re-deploys new secrets, it removes the original files, and the sandbox
  # no longer has permission to access the new files.

  systemd.user.services.sops-nix.Service.RemainAfterExit = true;

  sops = {
    age.keyFile = "/home/logan/.config/sops/age/keys.txt"; # must have no password!

    defaultSopsFile = ../../secrets/secrets.yaml;
    defaultSymlinkPath = "/run/user/1000/secrets";
    defaultSecretsMountPoint = "/run/user/1000/secrets.d";

    secrets = {
      github_ssh_key.path = "${config.home.homeDirectory}/.ssh/id_ed25519_github";

      tpv_ssh_key.path = "${config.home.homeDirectory}/.ssh/tpv_ssh_key";

      "gcp-shared-networks-reader.json" = {
        sopsFile = ../../secrets/gcp-shared-networks-reader.json;
        format = "binary";
        mode = "0400";
        path = "${config.home.homeDirectory}/agents/secrets/gcp-shared-networks-reader.json";
      };

      "dropbox/app_secret" = { };
      "dropbox/token" = { };
      "dropbox/app_key" = { };
    };

  };
}
