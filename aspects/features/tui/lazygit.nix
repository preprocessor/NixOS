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
      cfg = config.my.lazygit;
      yaml = pkgs.formats.yaml { };
    in
    {
      config = lib.mkIf cfg.enable {
        hj.packages = [ cfg.package ];

        programs.fish.shellFunctions.lg = {
          modifiers.wraps = "lazygit";
          body = /* fish */ ''
            set -x LAZYGIT_NEW_DIR_FILE ${config.hj.xdg.config.directory}/lazygit/newdir
            command lazygit $argv
            if test -f $LAZYGIT_NEW_DIR_FILE
              cd (cat $LAZYGIT_NEW_DIR_FILE)
              rm -f $LAZYGIT_NEW_DIR_FILE
            end
          '';
        };
      };

      options.my.lazygit = {
        enable = lib.mkEnableOption { };

        package = lib.mkPackageOption pkgs "lazygit" { } // {
          default = wrapPackage (
            { files, wlib, ... }:
            {
              package = pkgs.lazygit;
              env.LG_CONFIG_FILE = files.config;
              files.config = {
                path = "config/config.yml";
                file = wlib.yaml "config.yml" config.my.lazygit.settings;
              };
            }
          );
        };

        settings = lib.mkOption {
          inherit (yaml) type;
          default = { };
          description = "Options to go into lazygit's yaml config";
        };
      };
    };

  modules.features.desktop =
    {
      pkgs,
      lib,
      ...
    }:
    {
      my.lazygit = {
        enable = true;

        settings = {
          git = {
            autoFetch = false;
            overrideGpg = true;
            paging.colorArg = "always";
            update = {
              days = 365;
              method = "never";
            };
            diffRenderers = [
              { command = "${lib.getExe pkgs.hunk} pager --transparent-bg"; }
              { command = "${lib.getExe pkgs.hunk} pager --transparent-bg --mode=split"; }
            ];
          };

          color = {
            ui = true;

            diff-highlight = {
              oldNormal = "red bold";
              oldHighlight = "red bold 52";
              newNormal = "green bold";
              newHighlight = "green bold 22";
            };

            diff = {
              meta = "11";
              frag = "magenta bold";
              func = "146 bold";
              commit = "yellow bold";
              old = "red bold";
              new = "green bold";
              whitespace = "red reverse";
            };
          };

          gui = {
            expandFocusedSidePanel = true;
            expandedSidePanelWeight = 2;
            filterMode = "fuzzy";
            showNumstatInFilesView = true;
            showPanelJumps = false;
            showRandomTip = false;
            sidePanelWidth = 0.25;
            border = "single";
            mouseEvents = false;

            sidePanels = [
              [
                "files"
                "worktrees"
                "submodules"
              ]
              [
                "branches"
                "remotes"
                "tags"
              ]
              [
                "commits"
                "reflog"
                "stash"
              ]
            ];
          };

          keybinding = {
            universal = {
              jumpToBlock = [
                "1"
                "2"
                "3"
              ];
              focusMainView = "4";
            };
          };

          os = {
            # edit = ''if [ -n "$NVIM" ]; then nvim --server $NVIM --remote-send '<C-\><C-n><cmd>close<cr>' && nvim --server $NVIM --remote {{filename}}; else nvim {{filename}}; fi'';
            # editAtLine = ''if [ -n "$NVIM" ]; then nvim --server $NVIM --remote-send '<C-\><C-n><cmd>close<cr>' && nvim --server $NVIM --remote +{{line}} {{filename}}; else nvim +{{line}} {{filename}}; fi'';
            editInTerminal = true;
          };
        };
      };
    };

}
