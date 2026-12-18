{
  tack.inputs.attic-ui = {
    url = "xyz:attic-ui";
    group = "nix";
  };

  modules.core =
    {
      constants,
      inputs',
      config,
      pkgs,
      lib,
      ...
    }:
    let
      cfg = config.my.services.attic-ui;
    in
    {
      config = lib.mkMerge [
        {
          nix.settings = {
            extra-substituters = [ constants.cacheUrl ];
            extra-trusted-public-keys = [ constants.cacheKey ];
          };
        }

        (lib.mkIf cfg.enable {
          services.nginx.virtualHosts.${cfg.domain} = {
            enableACME = true;
            forceSSL = true;
            root = cfg.package;
            locations."/" = {
              tryFiles = "$uri $uri/ /200.html";
            };
          };
        })
      ];

      options.my.services.attic-ui = {
        enable = lib.mkEnableOption { };

        domain = lib.mkOption {
          type = lib.types.str;
        };

        settings = lib.mkOption {
          type = lib.types.json;
          default = { };
        };

        package = lib.mkOption {
          type = lib.types.package;
          default = pkgs.symlinkJoin {
            name = "attic-ui";
            paths = [
              inputs'.attic-ui.packages.attic-ui
              (pkgs.writeTextDir "config.json" (builtins.toJSON cfg.settings))
            ];
          };
        };
      };
    };

  modules.host.xyz =
    { config, constants, ... }:
    let
      attic = config.services.atticd;
    in
    {
      my.services.attic-ui = {
        enable = true;

        domain = "attic.${constants.domain}";

        settings = {
          subtitle = "wyspr's Nix Binary Cache";
          footer = constants.domain;
          defaultEndpoint = attic.settings."api-endpoint";
          defaultCache = "main";
          upstreamFallback = true;
          publicKeys.main = constants.cacheKey;
          specs."Cache" = "Attic";
          presets = [
            {
              label = "cache.${constants.domain}";
              endpoint = "https://cache.${constants.domain}";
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
          "allowed-hosts" = [ "cache.${constants.domain}" ];
          "api-endpoint" = "https://cache.${constants.domain}/";
          "garbage-collection" = {
            interval = "12 hours";
            "default-retention-period" = "14 days";
          };
        };
      };

      services.nginx.virtualHosts."cache.${constants.domain}" = {
        enableACME = true;
        forceSSL = true;

        # The global cap is 1m, but Nix cache uploads (nar/closure uploads)
        # are far larger; lift the cap for this vhost only.
        extraConfig = ''
          client_max_body_size 0;
        '';

        locations."/" = {
          proxyPass = "http://${attic.settings.listen}";
          extraConfig = ''
            proxy_request_buffering off;

            # attic-ui is served from a different origin; browsers block its
            # fetch of /main/nix-cache-info and .narinfo files without CORS.
            # Scope the allowance to the UI origin and answer the preflight
            # that an optional bearer token triggers (atticd only does GET/HEAD).
            add_header Access-Control-Allow-Origin "https://attic.${constants.domain}" always;
            add_header Access-Control-Allow-Methods "GET, HEAD, OPTIONS" always;
            add_header Access-Control-Allow-Headers "Authorization" always;

            # A location-level add_header resets inheritance, so repeat the
            # HSTS header from commonHttpConfig here for the cache vhost.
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
    };

}
