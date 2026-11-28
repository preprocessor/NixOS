{
  modules.host.ramiel = {
    security = {
      sudo.enable = false;
      run0 = {
        enable = true;
        sudo-shim.enable = true;
        persistentAuth.enable = true;
      };
    };
  };

  modules.features.sudolessReboot =
    {
      constants,
      config,
      ...
    }:
    {
      security.polkit = {
        enable = true;

        extraConfig = ''
          polkit.addRule(function (action, subject) {
            if (
              subject.isInGroup("wheel") &&
              [
                "org.freedesktop.login1.reboot",
                "org.freedesktop.login1.reboot-multiple-sessions",
                "org.freedesktop.login1.power-off",
                "org.freedesktop.login1.power-off-multiple-sessions",
              ].indexOf(action.id) !== -1
            ) {
              return polkit.Result.YES;
            }
          });
        '';
      };

      security.sudo = {
        extraRules = [
          {
            users = [ constants.username ];
            commands = [
              {
                command = "${config.systemd.package}/bin/systemctl reboot";
                options = [ "NOPASSWD" ];
              }
              {
                command = "${config.systemd.package}/bin/reboot";
                options = [ "NOPASSWD" ];
              }
            ];
          }
        ];
      };
    };
}
