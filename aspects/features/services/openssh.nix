{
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
