# Import this module on an x86_64 NixOS desktop with X11 or XWayland.
# Close rekordbox, rebuild, replug the DDJ-FLX4, then run `rekordbox-flx4`.
# In rekordbox: Performance mode → Preferences → Audio → DDJ-FLX4.
{ config, lib, pkgs, ... }:
let
  cfg = config.programs.rekordbox-flx4;
  archive = pkgs.fetchurl {
    url = "https://github.com/MrNorm/rekordbox-wine/releases/download/v0.3.0/rekordbox-wine-git-0.3.0.r34.gaa88b51-1-x86_64-bundled-wine11.18.pkg.tar.zst";
    hash = "sha256-DR3vXxUMouvZ5HE7gRsKVeOw+jmRoZCr/eBxO5TRd4E=";
  };
  installer = pkgs.fetchurl {
    url = "https://cdn.rekordbox.com/files/20261127144248/Install_rekordbox_x64_7_3_0.zip";
    hash = "sha256-BkHBqsWI0ztOg2e/OuUojl00wtsmiwTzaWBvkC2W6+k=";
  };
  arial = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/pushcx/corefonts/master/arial32.exe";
    hash = "sha256-hSl6TRRunIesb3SCJzS97l9LKnItfqpYS38sv3b0ePY=";
  };
  runtime = pkgs.runCommand "rekordbox-wine-11.18" {
    nativeBuildInputs = [ pkgs.zstd pkgs.patchelf ];
  } ''
    mkdir -p "$out"
    tar --zstd -xf ${archive} --strip-components=4 -C "$out" usr/lib/rekordbox-wine/wine
    for exe in "$out/bin/wine" "$out/bin/wineserver" "$out/lib/wine/x86_64-unix/wine"; do
      patchelf --set-interpreter ${pkgs.stdenv.cc.bintools.dynamicLinker} "$exe"
    done
    "$out/bin/wine" --version | grep -F 'wine-11.18'
  '';
  libs = lib.makeLibraryPath (with pkgs; [
    stdenv.cc.cc.lib alsa-lib libpulseaudio dbus systemd libusb1 libpcap
    libglvnd vulkan-loader libdrm fontconfig freetype gnutls krb5 libunwind
    libx11 libxext libxi libxrandr libxcursor libxrender libxfixes libxcomposite
    libxxf86vm libxinerama libxkbcommon sdl2-compat
  ]);
  launcher = pkgs.writeShellApplication {
    name = "rekordbox-flx4";
    runtimeInputs = with pkgs; [ coreutils util-linux cabextract unzip ];
    text = ''
      base="''${XDG_DATA_HOME:-$HOME/.local/share}/rekordbox-linux"
      export WINEPREFIX="$base/prefix"
      export WINELOADER="${runtime}/bin/wine" WINESERVER="${runtime}/bin/wineserver"
      export PATH="${runtime}/bin:$PATH"
      export LD_LIBRARY_PATH="${libs}:/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
      export WINEDLLOVERRIDES="winemenubuilder.exe=d"
      export WINEDEBUG="''${WINEDEBUG:-fixme-all}"
      mkdir -p "$base"
      exec 9>"$base/launcher.lock"
      flock -n 9 || { echo "rekordbox-flx4 is already running." >&2; exit 1; }

      exe="$WINEPREFIX/drive_c/Program Files/rekordbox/rekordbox 7.3.0/rekordbox.exe"
      if [[ ! -e "$base/.setup-7.3.0-v1" || ! -f "$exe" ]]; then
        (
          tmp=$(mktemp -d)
          trap 'rm -rf -- "$tmp"' EXIT
          if [[ ! -f "$WINEPREFIX/system.reg" ]]; then
            wine wineboot -i
            wineserver -w
          fi
          wine reg add 'HKCU\Software\Wine\Drivers' /v Graphics /d x11 /f
          wine reg add 'HKCU\Software\Wine\Drivers' /v Audio /d alsa /f
          cabextract -q -L -d "$tmp" ${arial}
          for spec in 'Arial:arial' 'Arial Bold:arialbd' 'Arial Italic:ariali' 'Arial Bold Italic:arialbi'; do
            font="''${spec#*:}.ttf"
            dest="$WINEPREFIX/drive_c/windows/Fonts/$font"
            [[ -f "$dest" ]] || install -Dm644 "$tmp/$font" "$dest"
            wine reg add 'HKLM\Software\Microsoft\Windows NT\CurrentVersion\Fonts' \
              /v "''${spec%:*} (TrueType)" /d "$font" /f
          done
          settings="$WINEPREFIX/drive_c/users/$(id -un)/AppData/Roaming/Pioneer/rekordbox6/rekordbox3.settings"
          if [[ ! -e "$settings" ]]; then
            mkdir -p "$(dirname "$settings")"
            printf '%s\n' '<PROPERTIES>' '<VALUE name="WasapiPolling" val="1"/>' \
              '<VALUE name="AudioBufferSize" val="512"/>' '</PROPERTIES>' > "$settings"
          fi
          if [[ ! -f "$exe" ]]; then
            unzip -q ${installer} 'Install_rekordbox_x64_7_3_0.exe' -d "$tmp"
            wine "$tmp/Install_rekordbox_x64_7_3_0.exe" /S /Lang=ENGLISH
          fi
          [[ -s "$exe" ]] || { echo "Installer did not produce $exe" >&2; exit 1; }
          touch "$base/.setup-7.3.0-v1"
        )
      fi
      # GUI scale: Wine DPI (96 = 100%, 120 = 125%, 144 = 150%, 192 = 200%).
      wine reg add 'HKCU\Control Panel\Desktop' /v LogPixels /t REG_DWORD \
        /d "''${REKORDBOX_DPI:-144}" /f
      cd "$(dirname "$exe")"
      exec "$WINELOADER" "$exe" "$@"
    '';
  };
  # uaccess must be set BEFORE systemd's 73-seat-late.rules. NixOS's
  # services.udev.extraRules lands at 99 and would be too late.
  rules = pkgs.writeTextFile {
    name = "ddj-flx4-udev";
    destination = "/lib/udev/rules.d/70-ddj-flx4.rules";
    text = ''
      SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="2b73", ATTR{idProduct}=="0045", TAG+="uaccess"
      SUBSYSTEM=="hidraw", ATTRS{idVendor}=="2b73", ATTRS{idProduct}=="0045", TAG+="uaccess"
    '';
  };
in
{
  options.programs.rekordbox-flx4.disableMidiThrough = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Stop the virtual ALSA Midi Through port claiming Wine's first MIDI
      connection. Takes effect after reboot and affects other MIDI apps too.
      Set false if you need the virtual port for another application.
    '';
  };
  config = {
    assertions = [{
      assertion = pkgs.stdenv.hostPlatform.system == "x86_64-linux";
      message = "The pinned rekordbox Wine runtime requires x86_64 Linux.";
    }];
    services.udev.packages = [ rules ];
    hardware.graphics.enable = true;
    boot.kernelModules = [ "snd_usb_audio" "snd_seq_midi" ];
    boot.blacklistedKernelModules = lib.optional cfg.disableMidiThrough "snd_seq_dummy";
    environment.systemPackages = [
      launcher
      (pkgs.makeDesktopItem {
        name = "rekordbox-flx4";
        desktopName = "rekordbox (DDJ-FLX4)";
        exec = "${launcher}/bin/rekordbox-flx4";
        icon = "multimedia-player";
        categories = [ "AudioVideo" "Audio" "Music" ];
      })
    ];
  };
}
