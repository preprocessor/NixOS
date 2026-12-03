{
  modules.host.xyz =
    { constants, ... }:
    {
      services.openssh = {
        enable = true;
        openFirewall = true;
        settings = {
          PermitRootLogin = "no";
          PasswordAuthentication = false;
          PermitEmptyPasswords = false;
          KbdInteractiveAuthentication = false;
          # Only the admin account and the forgejo git shell may log in.
          AllowUsers = [
            constants.username
            "git"
          ];
        };
      };

      users.users.${constants.username}.openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB090gyVUFUA85M9cAjah1Me0juj+ZvfKjr8WZqrSAjm"
      ];
    };

  modules.host.ramiel =
    { constants, ... }:
    {
      # Resolve the dashboard to the local end of the tunnel (browsed as
      # https://stats.wyspr.xyz:8443; no privileged local port needed).
      networking.extraHosts = "127.0.0.1 stats.${constants.domain}";

      my.openssh.settings.Host = {
        "github.com" = {
          HostName = "github.com";
          User = "git";
          IdentityFile = "~/.ssh/id_ed25519";
          IdentitiesOnly = "yes";
        };

        "goaccess" = {
          HostName = "xyz.${constants.domain}";
          User = constants.username;
          LocalForward = [ "8443 127.0.0.1:443" ];
          ExitOnForwardFailure = "yes";
          ServerAliveInterval = 30;
        };
      };
    };
}
