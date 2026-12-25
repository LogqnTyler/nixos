{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  imports = [
    ../../modules/home-manager
    inputs.sops-nix.homeManagerModules.sops
  ];
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "logan";
  home.homeDirectory = "/home/logan";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.05"; # Please read the comment before changing.
  dconf.settings = {
    "org/gnome/desktop/input-sources" = {
      xkb-options = [ "caps:swapescape" ];
    };

    "org/gnome/desktop/peripherals/keyboard" = {
      delay = lib.hm.gvariant.mkUint32 150;
      repeat-interval = lib.hm.gvariant.mkUint32 50;
    };
  };

  sops = {
    age.keyFile = "/home/logan/.config/sops/age/keys.txt"; # must have no password!

    defaultSopsFile = ../../secrets/secrets.yaml;
    defaultSymlinkPath = "/run/user/1000/secrets";
    defaultSecretsMountPoint = "/run/user/1000/secrets.d";

    secrets.github_ssh_key.path = "${config.home.homeDirectory}/.ssh/id_ed25519_github";
    secrets.tpv_ssh_key.path = "${config.home.homeDirectory}/.ssh/tpv_ssh_key";

    secrets."gcp-shared-networks-reader.json" = {
      sopsFile = ../../secrets/gcp-shared-networks-reader.json;
      format = "binary";
      mode = "0400";
      path = "${config.home.homeDirectory}/agents/secrets/gcp-shared-networks-reader.json";
    };

  };

  programs = {
    ssh.enable = true;

    fuzzel.enable = true;

    readline = {
      enable = true;

      variables = {
        completion-ignore-case = "on";
      };
    };

    starship.enable = true;

    sioyek.enable = true;

    btop.enable = true;

  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "application/pdf" = [ "sioyek.desktop" ];
      "text/html" = [ "brave-browser.desktop" ];
      "x-scheme-handler/http" = [ "brave-browser.desktop" ];
      "x-scheme-handler/https" = [ "brave-browser.desktop" ];
      "x-scheme-handler/about" = [ "brave-browser.desktop" ];
      "x-scheme-handler/unknown" = [ "brave-browser.desktop" ];
      "x-scheme-handler/mailto" = [ "brave-browser.desktop" ];
      "x-scheme-handler/jetbrains" = [ "jetbrainsd.desktop" ];
      "x-scheme-handler/claude-cli" = [ "claude-code-url-handler.desktop" ];
    };
  };

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    hello
    signal-desktop
    jetbrains.idea
    gh
    statix

    google-cloud-sdk

    age
    sops

    vlc

    mixxx

    (whatsapp-electron.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace src/main.js --replace-fail \
          $'e.preventDefault();\n\t\t\tthis.window.hide();' \
          'this.isQuit = true;'
      '';
    }))

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  programs.bash = {
    enable = true;

    shellAliases = {
      g = "lazygit";
      gcm = "git commit -m";
      gcam = "git commit -a -m";
      gcad = "git commit -a --amend";
      ".." = "cd ..";
      "..." = "cd ../..";
    };

    # Makes zoxide come after starship
    initExtra = lib.mkOrder 2000 ''
        eval "$(zoxide init bash)"
      alias cd="zd"

      zd() {
        if (( $# == 0 )); then
          builtin cd ~ || return
        elif [[ -d $1 ]]; then
          builtin cd "$1" || return
        else
          if ! z "$@"; then
            echo "Error: Directory not found"
            return 1
          fi

          printf "\U000F17A9 "
          pwd
        fi
      }
    '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/logan/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    # EDITOR = "emacs";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
