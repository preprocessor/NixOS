{
  modules.host.ramiel =
    { config, ... }:
    {
      # Keep ntfs3 ADS disabled on the NTFS drive; Wine prefixes hang with kernel 7.3's ADS default.
      services.udisks2.settings."mount_options.conf" = {
        "/dev/disk/by-uuid/A870D82570D7F850" = {
          "ntfs:ntfs3_defaults" = "uid=$UID,gid=$GID,noads";
          "ntfs:ntfs3_allow" =
            "uid=$UID,gid=$GID,umask,dmask,fmask,iocharset,discard,nodiscard,sparse,nosparse,hidden,nohidden,sys_immutable,nosys_immutable,showmeta,noshowmeta,prealloc,noprealloc,hide_dot_files,nohide_dot_files,windows_names,nocase,case,noads";
        };
      };

      systemd.services.udisks2.restartTriggers = [
        config.environment.etc."udisks2/mount_options.conf".source
      ];
    };
}
