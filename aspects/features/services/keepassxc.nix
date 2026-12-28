{
  modules.features.desktop =
    { pkgs, lib, ... }:
    {
      environment.systemPackages = [ pkgs.keepassxc ];

      # polkitd only scans system action dirs; the package lives in the user profile.
      # environment.etc."polkit-1/actions/org.keepassxc.KeePassXC.policy".source =
      #   "${pkgs.keepassxc}/share/polkit-1/actions/org.keepassxc.KeePassXC.policy";

      hj.systemd.services.keepassxc = {
        description = "keepassxc ";
        after = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];
        wantedBy = [ "graphical-session.target" ];
        serviceConfig = {
          Type = "simple";
          ExecStart = "${lib.getExe pkgs.keepassxc}";
          Restart = "always";
          RestartSec = 1;
        };
      };

      my.hyprland.windowrules.keepass = [
        {
          name = "keepassxc_rule";
          match.class = "^org.keepassxc.KeePassXC$";
          rules = {
            tag = "+hidden";
            workspace = "special:keepass";
          };
        }
      ];
    };
}
