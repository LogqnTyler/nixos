# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

{

  imports = [
    # Include the results of the hardware scan.
    inputs.home-manager.nixosModules.default
  ];

  options = {
    useNiri = lib.mkEnableOption "Enable Niri";
    useDux = lib.mkEnableOption "Enable DUX";
    useNoctalia = lib.mkEnableOption "Enable Noctalia";
    useCustomDesktop = lib.mkEnableOption "Enable my own custom desktop";
  };

  config = {

    # Bootloader.
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # Use latest kernel.
    boot.kernelPackages = pkgs.linuxPackages_latest;

    # DONT define hostname since it conflicts with fw13's name'
    # networking.hostName = "logan-laptop"; # Define your hostname.
    # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

    # Configure network proxy if necessary
    # networking.proxy.default = "http://user:password@proxy:port/";
    # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

    # Enable networking
    networking.networkmanager.enable = true;

    # Set your time zone.
    time.timeZone = "America/New_York";

    # Select internationalisation properties.
    i18n.defaultLocale = "en_US.UTF-8";

    i18n.extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };

    # GNOME unless the host enables niri.
    services.desktopManager.gnome.enable = !config.useNiri;

    # Enable the GNOME Desktop Environment.
    services.xserver.displayManager.gdm = {
      enable = !config.useNiri;
    };

    # if niri is enabled, we have to manually install Nautilus
    programs.niri.useNautilus = config.useNiri; # already the default when programs.niri.enable = true
    services.gvfs.enable = config.useNiri;

    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    # Configure keymap in X11
    services.xserver.xkb = {
      layout = "us";
      variant = "";
    };

    # Enable CUPS to print documents.
    services.printing.enable = true;
    services.printing.drivers = [ pkgs.brlaser ];

    # Enable bluetooth
    hardware.bluetooth.enable = true;

    # enable connection to iphone with usb (For hotspot)
    services.usbmuxd = {
      enable = true;
    };
    systemd.services.usbmuxd.serviceConfig.TimeoutStopSec = 5;

    # Enable sound with pipewire.
    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      #jack.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
    };

    # Enable touchpad support (enabled default in most desktopManager).
    # services.xserver.libinput.enable = true;

    services.tailscale.enable = true;
    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users."logan" = {
      isNormalUser = true;
      description = "Logan Foster";
      extraGroups = [
        "networkmanager"
        "wheel"
      ];
      packages = with pkgs; [
        brave
        uv
        #  thunderbird
        remmina # for remoting into my macos vm
      ];
    };

    programs.nix-ld.enable = true;

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    # set keep derevations to true so that we keep thinkgs like ghc docks between cleanups
    nix.settings.keep-outputs = true;

    home-manager = {
      useGlobalPkgs = true;
      extraSpecialArgs = { inherit inputs; };
      users = {
        "logan" = import ./home.nix;
      };
    };

    # setup docker in rootless mode
    virtualisation.docker = {
      enable = false;

      rootless = {
        enable = true;
        setSocketVariable = true;
        # Optionally customize rootless Docker daemon settings
        daemon.settings = {
          data-root = "~/.local/docker";
        };
      };
    };

    # Allow unfree packages
    nixpkgs.config.allowUnfree = true;

    # List packages installed in system profile. To search, run:
    # $ nix search wget
    environment.systemPackages = with pkgs; [
      parted
      git
      wl-clipboard
      unzip
      zoxide

      ghostty.terminfo
      bluez

      (wineWow64Packages.unstable.override { embedInstallers = true; })
      winetricks
      #  wget
      #
      gparted

      imgcat

      bluebubbles

    ];

    security.polkit.enable = true;

    programs.direnv.enable = true;

    # Some programs need SUID wrappers, can be configured further or are
    # started in user sessions.
    # programs.mtr.enable = true;
    # programs.gnupg.agent = {
    #   enable = true;
    #   enableSSHSupport = true;
    # };

    # List services that you want to enable:

    # Enable the OpenSSH daemon.
    # services.openssh.enable = true;

    # Open ports in the firewall.
    # networking.firewall.allowedTCPPorts = [ ... ];
    # networking.firewall.allowedUDPPorts = [ ... ];
    # Or disable the firewall altogether.
    # networking.firewall.enable = false;

    # This value determines the NixOS release from which the default
    # settings for stateful data, like file locations and database versions
    # on your system were taken. It‘s perfectly fine and recommended to leave
    # this value at the release version of the first install of this system.
    # Before changing this value read the documentation for this option
    # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
    system.stateVersion = "26.05"; # Did you read the comment?
  };

}
