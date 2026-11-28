{
  modules.host.xyz = {
    services.nginx = {
      enable = true;
      clientMaxBodySize = "1m";
      recommendedProxySettings = true;
      recommendedTlsSettings = true;
      recommendedOptimisation = true;
      recommendedGzipSettings = true;

      # http{}-level defaults: hide the nginx version banner and pin clients
      # to HTTPS. Merged with the log_format/access_log block in the GoAccess
      # module (commonHttpConfig is a list of lines).
      commonHttpConfig = ''
        server_tokens off;
        add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
      '';

      virtualHosts = {
        # Catch-all for requests that name no vhost: a bare IP, an unknown Host
        # header, or an SNI nothing here serves. Without this nginx answers such
        # requests with the alphabetically-first server block.
        # TLS handshakes for unknown names are rejected before
        # a certificate is sent, and plain-HTTP requests get 444 (connection
        # closed, no response). fail2ban's nginx-deny jail below counts 444s.
        "catch-all" = {
          serverName = "_";
          default = true;
          rejectSSL = true;
          extraConfig = ''
            return 444;
          '';
        };
      };
    };

    security.acme.defaults.email = "wyspr+acme@wyspr.xyz";
    security.acme.acceptTerms = true;

    networking.enableIPv6 = false;
    networking.firewall.allowedTCPPorts = [
      80
      443
    ];
  };
}
