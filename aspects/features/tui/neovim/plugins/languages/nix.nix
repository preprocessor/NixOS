{
  modules.features.nixvim =
    { constants, pkgs, hostName, ... }:
    {
      extraPackages = [ pkgs.nixfmt-rs ];

      lsp.servers.nixd = {
        enable = true;

        config.settings.nixd = {
          nixpkgs.expr = "import <nixpkgs> { }";
          formatting.command = [ "nixfmt" ];
          options = {
            nixos.expr = ''(builtins.getFlake ("git+file://" + toString ${constants.cfgdir}/)).nixosConfigurations.${hostName}.options'';
            # hjem.expr = "(builtins.getFlake (builtins.toString ${constants.cfgdir}/)).nixosConfigurations.ramiel.options.hjem.users.type.getSubOptions []";
            # wrappers. expr = "(builtins.getFlake ("git+file://" + toString ${constants.cfgdir}/)).nixosConfigurations.ramiel.config.wrappers";
          };
        };
      };

      plugins = {
        nix.enable = true;
        conform-nvim.settings.formatters_by_ft.nix = [ "nixfmt" ];
      };
    };
}
