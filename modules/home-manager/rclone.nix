{
  lib,
  config,
  pkgs,
  ...
}:
{
  #prevents rclone from restarting every 30s when shai is unreachable
  systemd.user.services."rclone-mount:.home.logan@shaihulud".Service.Restart = lib.mkForce "no";
  programs.rclone = {
    enable = true;
    remotes = {
      dropbox = {
        config = {
          type = "dropbox";
          client_id = config.sops.secrets."dropbox/app_key".path;
        };
        secrets = {
          client_secret = config.sops.secrets."dropbox/app_secret".path;
          token = config.sops.secrets."dropbox/token".path;
        };
      };

      shaihulud = {
        config = {
          type = "sftp";
          host = "shaihulud";
          user = "logan";
          ssh = "${pkgs.openssh}/bin/ssh -o ConnectTimeout=3 -o ServerAliveInterval=3 -o ServerAliveCountMax=2 logan@shaihulud";
        };
        mounts."/home/logan" = {
          enable = true;
          mountPoint = "${config.home.homeDirectory}/shaihulud";
          options = {
            vfs-cache-mode = "full";
            vfs-cache-max-size = "20G";
            dir-cache-time = "30s";
          };
        };
      };
    };
  };

}
