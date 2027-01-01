{
  tack.inputs.ratspace.url = "gh:orhun/ratspace";

  perSystem = { packages', ... }: {
    remotePackages.ratspace = packages'.ratspace.overrideAttrs {
      doCheck = false;
    };
  };

  modules.features.ratspace =
    {
      self',
      pkgs,
      lib,
      ...
    }:
    {
      hj.packages = [
        self'.packages.ratspace
      ];

      xdg.portal = {
        enable = true;
        extraPortals = [
          pkgs.xdg-desktop-portal-wlr
          pkgs.xdg-desktop-portal-gtk
        ];
        config.ratspace = {
          default = [ "gtk" ];
          "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
        };
      };

      systemd.user.targets.ratspace-session = {
        bindsTo = [ "graphical-session.target" ];
        wants = [ "graphical-session-pre.target" ];
        after = [ "graphical-session-pre.target" ];
      };

      programs.bash.loginShellInit = /* bash */ ''
        if [[ -z "$DISPLAY" && -z "$WAYLAND_DISPLAY" && "$(tty)" == '/dev/tty1' ]]; then
          exec ${lib.getExe self'.packages.ratspace}
        fi
      '';
    };
}
