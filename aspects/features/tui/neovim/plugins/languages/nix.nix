{
  tack.inputs.nib = {
    url = "gh:manic-systems/nib";
  };

  perSystem = { packages', ... }: {
    remotePackages = { inherit (packages') nib; };
  };

  modules.features.nixvim =
    { constants, self', pkgs, hostName, ... }:
    let
      flakeExpr = ''builtins.getFlake ("git+file://" + toString ${constants.cfgdir})'';
      hostExpr = "(${flakeExpr}).nixosConfigurations.${hostName}";
    in
    {
      plugins = {
        nix = {
          enable = true;
          lazyLoad = {
            enable = true;
            settings = {
              ft = [ "nix" ];
            };
          };
        };
        conform-nvim = {
          settings = {
            formatters_by_ft = {
              nix = [ "nixfmt" ];
            };
          };
        };
      };
      lsp.servers.nixd = {
        enable = true;
        config.settings.nixd = {
          nixpkgs.expr = "${hostExpr}.pkgs";
          formatting.command = [ "nixfmt" ];
          options.nixos.expr = "${hostExpr}.options";
        };
      };
      lsp.servers.nib = {
        enable = true;
        package = self'.packages.nib;
        config = {
          cmd = [
            "nib"
            "lsp"
          ];
          filetypes = [ "nix" ];
          root_markers = [
            "nib.toml"
            "flake.nix"
            ".git"
          ];
        };
      };
      extraPackages = with pkgs; [ nixfmt-rs ];
    };
}
