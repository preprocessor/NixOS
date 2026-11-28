{
  modules.core =
    { config, lib, ... }:
    {
      options.my.backup = {
        enable = lib.mkEnableOption "restic backups for host data";

        repository = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = ''
            Restic repository URL. Required when `my.backup.enable` is true.
            There is deliberately no default: enabling backups must name a real
            destination instead of silently targeting a placeholder.
          '';
        };

        passwordFile = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = ''
            Path to a file containing the restic repository password. Required
            when `my.backup.enable` is true. Point this at a sops-nix secret
            rather than a plaintext file.
          '';
        };
      };

      config.assertions = lib.mkIf config.my.backup.enable [
        {
          assertion = config.my.backup.repository != null;
          message = "my.backup.repository must be set when my.backup.enable is true";
        }
        {
          assertion = config.my.backup.passwordFile != null;
          message = "my.backup.passwordFile must be set when my.backup.enable is true";
        }
      ];
    };

  modules.host.xyz =
    { config, lib, ... }:
    {
      # The NixOS Forgejo module creates systemd.services.forgejo-dump and
      # systemd.timers.forgejo-dump, using services.forgejo.package and the
      # service's configured state/custom/work paths. This is independent of
      # restic: dumps are produced even while my.backup.enable is false.
      services.forgejo.dump = {
        enable = true;
        backupDir = "/var/lib/forgejo-dumps";
        interval = "daily";
      };

      services.restic.backups = lib.mkIf config.my.backup.enable {
        forgejo = {
          repository = config.my.backup.repository;
          passwordFile = config.my.backup.passwordFile;
          paths = [
            "/var/lib/forgejo"
            "/var/lib/forgejo-dumps"
          ];
          # Never copy a live SQLite database. The forgejo-dump archive is the
          # consistent DB artifact; the rest of /var/lib/forgejo holds repos,
          # LFS objects, and custom files.
          extraBackupArgs = [ "--exclude=/var/lib/forgejo/data/forgejo.db*" ];
          pruneOpts = [
            "--keep-daily 7"
            "--keep-weekly 4"
            "--keep-monthly 6"
            "--group-by host"
          ];
          initialize = true;
          timerConfig = {
            OnCalendar = "01:30";
            Persistent = true;
            RandomizedDelaySec = "30m";
          };
        };
      };
    };

  modules.host.ramiel =
    { config, lib, ... }:
    {
      services.restic.backups = lib.mkIf config.my.backup.enable {
        media = {
          repository = config.my.backup.repository;
          passwordFile = config.my.backup.passwordFile;
          paths = [
            "/var/lib/jellyfin"
            "/var/lib/lidarr"
          ];
          pruneOpts = [
            "--keep-daily 7"
            "--keep-weekly 4"
            "--keep-monthly 6"
            "--group-by host"
          ];
          initialize = true;
          timerConfig = {
            OnCalendar = "01:30";
            Persistent = true;
            RandomizedDelaySec = "30m";
          };
        };
      };
    };
}
