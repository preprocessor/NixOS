{
  modules.core =
    {
      wrapPackage,
      config,
      pkgs,
      lib,
      ...
    }:
    let
      cfg = config.my.starship;
    in
    {
      options.my.starship = {
        enable = lib.mkEnableOption { };
        enableFishIntegration = lib.mkEnableOption { };

        package = lib.mkPackageOption pkgs "starship" { } // {
          default = wrapPackage (
            { files, wlib, ... }:
            {
              package = pkgs.starship;
              env.STARSHIP_CONFIG = files.config;
              files.config = {
                path = "config/starship.toml";
                file = wlib.toml "starship.toml" config.my.starship.settings;
              };
            }
          );
        };

        settings = lib.mkOption {
          type = lib.types.toml;
          default = { };
          description = "Options to go into starship's toml config";
        };
      };

      config = lib.mkIf cfg.enable {
        hj.packages = [ cfg.package ];

        programs.fish.interactiveShellInit = lib.mkIf cfg.enableFishIntegration ''
          if test "$TERM" != "dumb"
            ${lib.getExe cfg.package} init fish | source
            enable_transience
          end
        '';
      };
    };

  modules.features.cli = {
    my.starship = {
      enable = true;
      enableFishIntegration = true;

      settings = {
        add_newline = false;

        right_format = "$nix_shell";

        nix_shell.format = "[ nix-shell](cyan)";

        git_status.format = "[($all_status$ahead_behind)](fg:blue bold)";

        character = {
          success_symbol = " [](bright-green) ";
          error_symbol = " [](bright-red) ";
          vimcmd_symbol = " [󰏤](bright-blue) ";
          vimcmd_visual_symbol = " [󰈈](bright-yellow) ";
        };

        directory = {
          style = "bold";
          format = "[$path]($style)";
          truncation_length = 3;
          truncation_symbol = "…/";
          home_symbol = "󰜥";
        };

        directory.substitutions = {
          "NixOS" = " ";
        };

        git_branch = {
          symbol = "";
          format = "[ $symbol $branch](fg:blue bold)";
        };
      };
    };
  };

  modules.host.ramiel = {
    my.starship.settings.format = "$directory$git_branch$character";
  };

  modules.host.xyz = {
    my.starship.settings.format = "$hostname$directory$git_branch";
  };
}
