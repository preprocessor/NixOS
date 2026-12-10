{
  modules.features.desktop =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    let
      cfg = config.my.polkit;
    in
    {
      options.my.polkit.gnomeAgent = lib.mkEnableOption { } // {
        description = "polkit-gnome authentication agent (fallback when Quickshell is not the session agent)";
      };

      config = {
        security.polkit.enable = true;

        systemd.user.services.polkit-agent = lib.mkIf cfg.gnomeAgent {
          description = "PolicyKit Authentication by Gnome";
          wantedBy = [ "graphical-session.target" ];
          after = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          serviceConfig = {
            Type = "simple";
            ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
            Restart = "on-failure";
            RestartSec = 1;
            TimeoutStopSec = 10;
          };
        };

        my.hyprland.windowrules.polkit = lib.mkIf cfg.gnomeAgent [
          {
            match.class = "^polkit-gnome-authentication-agent-1$";
            rules = {
              pin = true;
              float = true;
              center = true;
              no_close_for = true;
            };
          }
        ];
      };
    };
}
