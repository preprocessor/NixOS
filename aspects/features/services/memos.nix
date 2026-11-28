{
  modules.host.xyz =
    { config, constants, ... }:
    let
      cfg = config.services.memos;
      domain = "notes.${constants.domain}";
    in
    {
      services.memos = {
        enable = true;

        settings = {
          MEMOS_MODE = "prod";
          MEMOS_ADDR = "127.0.0.1";
          MEMOS_PORT = "5230";
          MEMOS_DATA = cfg.dataDir;
          MEMOS_DRIVER = "sqlite";
          MEMOS_INSTANCE_URL = "https://${domain}";
        };
      };

      # Memos 0.31 reads instance settings from /etc/secrets on every startup.
      # Keep anonymous visitors out and close registration after the first
      # (admin) account is created.
      environment.etc."secrets/memos-instance-setting-access.json".text = ''
        {
          "key": "ACCESS",
          "accessSetting": {
            "accessMode": "INSTANCE_ACCESS_MODE_PRIVATE"
          }
        }
      '';

      environment.etc."secrets/memos-instance-setting-general.json".text = ''
        {
          "key": "GENERAL",
          "generalSetting": {
            "disallowUserRegistration": true
          }
        }
      '';

      services.nginx.virtualHosts.${domain} = {
        enableACME = true;
        forceSSL = true;

        # Attachment uploads exceed the global 1m request-body cap; lift it
        # for this vhost only.
        extraConfig = ''
          client_max_body_size 64m;
        '';

        locations."/" = {
          proxyPass = "http://${cfg.settings.MEMOS_ADDR}:${cfg.settings.MEMOS_PORT}";
          proxyWebsockets = true;
        };
      };
    };
}
