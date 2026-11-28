{
  modules.host.xyz =
    { config, pkgs, ... }:
    let
      cfg = config.services.atticd;
    in
    {
      my.services.attic-ui = {
        enable = true;

        domain = "attic.wyspr.xyz";

        settings = {
          subtitle = "wyspr's Nix Binary Cache";
          footer = "wyspr.xyz";
          defaultEndpoint = cfg.settings."api-endpoint";
          defaultCache = "main";
          upstreamFallback = true;
          publicKeys.main = "main:Rz328YhW+fhUPvBBhMyJyaF6XVOTh5oAzMKr0RO3ySQ=";
          specs."Cache" = "Attic";
          presets = [
            {
              label = "cache.wyspr.xyz";
              endpoint = "https://cache.wyspr.xyz";
              cacheName = "main";
            }
          ];
        };
      };

      services.atticd = {
        enable = true;
        environmentFile = config.sops.templates."atticd.env".path;
        settings = {
          listen = "127.0.0.1:8080";
          "allowed-hosts" = [ "cache.wyspr.xyz" ];
          "api-endpoint" = "https://cache.wyspr.xyz/";
          "garbage-collection" = {
            interval = "12 hours";
            "default-retention-period" = "14 days";
          };
        };
      };

      services.nginx.virtualHosts."cache.wyspr.xyz" = {
        enableACME = true;
        forceSSL = true;

        # The global cap is 1m, but Nix cache uploads (nar/closure uploads)
        # are far larger; lift the cap for this vhost only.
        extraConfig = ''
          client_max_body_size 0;
        '';

        locations."/" = {
          proxyPass = "http://${cfg.settings.listen}";
          extraConfig = ''
            proxy_request_buffering off;

            # attic-ui is served from a different origin; browsers block its
            # fetch of /main/nix-cache-info and .narinfo files without CORS.
            # Scope the allowance to the UI origin and answer the preflight
            # that an optional bearer token triggers (atticd only does GET/HEAD).
            add_header Access-Control-Allow-Origin "https://attic.wyspr.xyz" always;
            add_header Access-Control-Allow-Methods "GET, HEAD, OPTIONS" always;
            add_header Access-Control-Allow-Headers "Authorization" always;

            # A location-level add_header resets inheritance, so repeat the
            # HSTS header from commonHttpConfig here for cache.wyspr.xyz.
            add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
            if ($request_method = OPTIONS) {
              return 204;
            }
          '';
        };
      };

      sops.templates."atticd.env".content = ''
        ATTIC_SERVER_TOKEN_RS256_SECRET_BASE64=${config.sops.placeholder.attic_rs256_secret}
      '';

      environment.systemPackages = [ pkgs.attic-client ];
    };

  modules.core = {
    nix.settings = {
      extra-substituters = [ "https://cache.wyspr.xyz/main" ];
      extra-trusted-public-keys = [ "main:Rz328YhW+fhUPvBBhMyJyaF6XVOTh5oAzMKr0RO3ySQ=" ];
    };
  };
}
