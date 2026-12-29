# ssh.nix
{ ... }:

{
  programs.ssh = {
    enable = true;

    matchBlocks."*".setEnv.TERM = "xterm-256color";

    settings = {
      thebeast = {
        HostName = "100.78.220.41";
        User = "tpv";
        RequestTTY = "yes";
        RemoteCommand = "cd ~/LoganData && exec $SHELL -l";
      };

      shaihulud = {
        HostName = "shaihulud";
        User = "logan";
      };

      portal = {
        HostName = "portal.cs.virginia.edu";
        User = "zup7mn";
      };

      gpusrv = {
        HostName = "gpusrv03";
        User = "zup7mn";
        ProxyJump = "portal";
      };

      mini = {
        HostName = "mini";
        User = "logan";
      };

      worker2 = {
        HostName = "worker2";
        User = "logan";
      };
    };
  };
}
