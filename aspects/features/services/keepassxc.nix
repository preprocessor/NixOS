{
  modules.features.desktop =
    { pkgs, lib, ... }:
    {
      hj.packages = [ pkgs.keepassxc ];

      hj.systemd.services.keepassxc = {
        description = "keepassxc ";
        after = [ "graphical-session.target" ];
        wantedBy = [ "graphical-session.target" ];
        serviceConfig = {
          Type = "simple";
          ExecStart = "${lib.getExe pkgs.keepassxc}";
          Restart = "on-failure";
        };
      };

      my.hyprland.windowrules.keepass = [
        {
          name = "hide keepassxc";
          match.class = "^org.keepassxc.KeePassXC$";
          rules.tag = "+hidden";
        }
      ];
    };
}
