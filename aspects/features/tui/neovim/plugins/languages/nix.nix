{
  tack.inputs.nib = {
    url = "gh:manic-systems/nib";
  };

  perSystem = { packages', ... }: {
    remotePackages = { inherit (packages') nib; };
  };

  modules.features.nixvim =
    { self', pkgs, ... }:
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
            ".nib.toml"
            ".nib"
            "flake.nix"
            ".git"
          ];
          # nib reads editor settings from initializationOptions
          # (see https://github.com/manic-systems/nib/blob/main/docs/configuration.md#editor-settings).
          init_options.nib = {
            configuration = { };
            configurationPreference = "editorFirst";
          };
        };
      };

      extraPackages = with pkgs; [ nixfmt-rs ];
    };
}
