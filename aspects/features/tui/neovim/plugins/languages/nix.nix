{
  modules.features.nixvim =
    { constants, pkgs, hostName, ... }:
    let
      flakeExpr = ''builtins.getFlake ("git+file://" + toString ${constants.cfgdir})'';
      hostExpr = "(${flakeExpr}).nixosConfigurations.${hostName}";
    in
    {
      extraPackages = [ pkgs.nixfmt-rs ];

      lsp.servers.nixd = {
        enable = true;

        config.settings.nixd = {
          nixpkgs.expr = "${hostExpr}.pkgs";
          formatting.command = [ "nixfmt" ];
          options.nixos.expr = "${hostExpr}.options";
        };
      };

      plugins = {
        nix.enable = true;
        conform-nvim.settings.formatters_by_ft.nix = [ "nixfmt" ];
      };
    };
}
