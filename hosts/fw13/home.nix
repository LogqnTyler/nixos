{ pkgs, ... }:

let
  opendj = pkgs.writeShellScriptBin "opendj" ''
    exec ${pkgs.appimage-run}/bin/appimage-run ${
      pkgs.fetchurl {
        url = "https://github.com/openwave-studio/opendj/releases/download/v0.9.7/openDJ-0.9.7-x86_64.AppImage";
        hash = "sha256-+aSxax0EtBO8aHIH58t1FRveVQjMDsGZrborSTdW7LU=";
      }
    } "$@"
  '';
in
{
  home.packages = [ opendj ];

  xdg.desktopEntries."app.opendj.openDJ" = {
    name = "openDJ";
    exec = "${opendj}/bin/opendj";
    categories = [
      "AudioVideo"
      "Audio"
      "Mixer"
    ];
    terminal = false;
  };
}
