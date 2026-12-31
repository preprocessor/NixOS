{
  tack.inputs.ncro.url = "github:manic-systems/ncro";

  perSystem = { packages', ... }: {
    remotePackages = { inherit (packages') ncro; };
  };

  modules.features.ncro = { inputs, ... }: {
    imports = [ inputs.ncro.nixosModules.ncro ];

    services.ncro = {
      enable = true;
      port = 8081;
      openFirewall = true;
      settings = {
        # Listen on all interfaces so other machines can reach the proxy.
        # The default is localhost.
        server.listen = ":8081";
        upstreams = [
          {
            url = "https://cache.nixos.org";
            priority = 10;
            public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
          }

          {
            url = "https://cache.wyspr.xyz/main";
            priority = 5;
            public_key = "main:Rz328YhW+fhUPvBBhMyJyaF6XVOTh5oAzMKr0RO3ySQ=";
          }
        ];
      };
    };

    nix.settings.substituters = [ "http://localhost:8081" ];
  };
}
