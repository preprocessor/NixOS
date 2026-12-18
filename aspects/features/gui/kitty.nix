{
  perSystem = { pkgs, ... }: {
    remotePackages.kitty = pkgs.kitty.overrideAttrs (o: {
      doCheck = false;
      patches = (o.patches or [ ]) ++ [
        (pkgs.fetchpatch2 {
          name = "kitty_shade_blocks";
          url = "https://gist.githubusercontent.com/preprocessor/b9a2c16d7df4a8ba0c02d1821887de50/raw/fc89ab6edfcd475915532219c40391263325bad4/shade-blocks.patch";
          hash = "sha256-caFaoUEpuF/stamyCFVtmrpfbRc1/2FWnt+slAVPopQ=";
        })
      ];
    });
  };

  modules.core =
    {
      wrapPackage,
      config,
      self',
      pkgs,
      lib,
      ...
    }:
    let
      inherit (lib)
        types
        mkOption
        literalExpression
        ;

      cfg = config.my.kitty;
    in
    {
      config = lib.mkIf cfg.enable {
        hj.packages = [ cfg.package ];

        fonts.packages = with pkgs; [
          nerd-fonts.symbols-only
          maple-mono.variable
          maple-mono.NF
        ];

        hj.xdg.mime-apps.default-applications =
          [
            "inode/directory"
            "terminal"
            "x-terminal-emulator"
            "application/x-shellscript"
          ]
          |> map (mime: lib.nameValuePair mime [ "kitty.desktop" ])
          |> lib.listToAttrs;

        my.hyprland = {
          startup =
            let
              cfg = config.my.kitty;
            in
            [
              ''hl.exec_cmd("${lib.getExe cfg.package}", { workspace = "2 silent" })''
              ''hl.exec_cmd("${lib.getExe cfg.package}", { workspace = "2 silent" })''
            ];

          lua.files."keybinds.kitty".content = /* lua */ ''
            local kitty_cwd = function(exec, exec_ops)
              local win = hl.get_active_window()
              if not win or win.class ~= "kitty" then
                hl.dispatch(hl.dsp.exec_raw(exec), exec_ops)
                return
              end
              -- Hyprland has no KITTY_LISTEN_ON variable; pass the socket explicitly.
              hl.dispatch(hl.dsp.exec_raw(
                "kitty @ --to ${cfg.settings.listen_on}-" .. win.pid ..
                " launch --type=os-window --cwd=current --source-window=state:focused || kitty -1"
              ))
            end

            hl.bind("SUPER + Return", function()
              kitty_cwd("kitty -1", { release = true, })
            end)

            hl.bind("SUPER + CTRL + Return", function()
              kitty_cwd("kitty --class float-kitty", { release = true, center = true })
            end)
            -- hl.bind("SUPER + Return", hl.dsp.exec_raw("kitty -1"), { release = true })
            --
            -- hl.bind("SUPER + CTRL + Return", hl.dsp.exec_raw("kitty --class float-kitty"), { release = true, center = true })
          '';

          windowrules.kitty = [
            {
              name = "float-kitty";
              match.class = "^float-kitty$";
              rules.float = true;
            }
          ];
        };
      };

      options.my.kitty = {
        enable = lib.mkEnableOption { };

        settings = mkOption {
          type =
            with types;
            attrsOf (oneOf [
              str
              bool
              int
              float
              (listOf (oneOf [
                str
                bool
                int
                float
              ]))
            ]);
          default = { };
          example = literalExpression ''
            {
              scrollback_lines = 10000;
              enable_audio_bell = false;
              update_check_interval = 0;
            }
          '';
          description = ''
            Key/value pairs written into `kitty.conf`.
            See <https://sw.kovidgoyal.net/kitty/conf.html>.
          '';
        };

        theme = mkOption {
          type = with lib.types; nullOr (either path lines);
          default = "";
          description = ''
            Color scheme for kitty
          '';
        };

        keybindings = mkOption {
          type = types.attrsOf types.str;
          default = { };
          example = literalExpression ''
            {
              "ctrl+c" = "copy_or_interrupt";
              "ctrl+f>2" = "set_font_size 20";
            }
          '';
          description = "Mapping of keybindings to actions.";
          apply = lib.mapAttrs' (name: value: lib.nameValuePair ("map " + name) value);
        };

        extraCfg = mkOption {
          type = types.lines;
          default = "";
          description = "Additional configuration appended verbatim to kitty.conf.";
        };

        package = lib.mkOption {
          default = wrapPackage (
            { files, ... }:
            {
              package = self'.packages.kitty;
              env.KITTY_CONFIG_DIRECTORY = files.config.dir;
              files.config = {
                path = "config/kitty.conf";
                file =
                  let
                    toKittyConfig = lib.concatMapAttrsStringSep "\n" (
                      name: value:
                      let
                        mkValue = v: v |> (if lib.isBool v then lib.boolToYesNo else toString);
                      in
                      if lib.isList value then
                        value |> lib.concatMapStringsSep "\n" (v: "${name} ${mkValue v}")
                      else
                        "${name} ${mkValue value}"
                    );
                  in
                  ''
                    # Settings
                    ${toKittyConfig cfg.settings}

                    # Keybindings
                    ${toKittyConfig cfg.keybindings}

                    # Theme
                    ${cfg.theme}
                  '';
              };
            }
          );
        };
      };
    };

  modules.features.desktop = { scheme, ... }: {
    my.kitty = {
      enable = true;

      settings = {
        font_family = ''family="Maple Mono NF" style="Medium"'';
        bold_font = ''family="Maple Mono NF" style="ExtraBold"'';
        italic_font = ''family="Maple Mono NF" style="Italic"'';
        bold_italic_font = ''family="Maple Mono NF" style="ExtraBold Italic"'';
        font_size = "14.5";

        font_features =
          let
            features = "+cv01 +cv02 +cv03 +cv09 +cv10 +cv38 +cv40 +cv41 +cv42 +cv43 +cv64 +cv66 +ss03 +ss07 +ss08 +ss09 +ss10 +ss11";
          in
          [
            "MapleMono-NF-Medium ${features}"
            "MapleMono-NF-ExtraBold ${features}"
            "MapleMono-NF-Italic ${features}"
            "MapleMono-NF-ExtraBoldItalic ${features}"
          ];

        mouse_map = [
          "right press ungrabbed combine : copy_to_clipboard : clear_selection"
          "left press ungrabbed mouse_selection drag_or_normal_select"
        ];

        allow_remote_control = "socket";
        listen_on = "unix:/tmp/kitty";

        env = "TERMINAL=kitty";

        resize_debounce_time = "0 0";

        disable_ligatures = "cursor";

        wayland_enable_ime = "no";

        remember_window_position = "no";

        draw_minimal_borders = "yes";
        update_check_interval = "0";
        allow_hyperlinks = "yes";

        shell_integration = "no-cursor";

        background_opacity = "0.98";

        scrollback_lines = "10000";
        wheel_scroll_multiplier = "5.0";

        strip_trailing_spaces = "smart";
        hide_window_decorations = "yes";

        enable_audio_bell = "no";
        visual_bell_duration = "0.0";

        confirm_os_window_close = "0";

        cursor = "none";
        cursor_trail = "1";
        cursor_trail_decay = "0.1 0.2";
        cursor_shape = "block";
        cursor_blink_interval = "0.5 ease-in-out";
        cursor_stop_blinking_after = "0.0";
        enabled_layouts = "splits,stack";

        detect_urls = "yes";
        url_style = "curly";
        mouse_hide_wait = "2.0";

        focus_follows_mouse = "no";
        cursor_shape_unfocused = "hollow";

        symbol_map = "U+e000-U+e00a,U+e0a0-U+e0a2,U+e0a3,U+e0b0-U+e0b3,U+e0b4-U+e0c8,U+e0ca,U+e0cc-U+e0d7,U+e200-U+e2a9,U+e300-U+e3e3,U+e5fa-U+e6b7,U+e700-U+e8ef,U+ea60-U+ec1e,U+ed00-U+efce,U+f000-U+f2ff,U+f300-U+f381,U+f400-U+f533,U+f0001-U+f1af0 Symbols Nerd Font Mono";

      };

      theme = with scheme; ''
        background ${base11}
        foreground ${base05}
        selection_background ${base05}
        selection_foreground ${base00}
        url_color ${base04}
        cursor ${base05}
        cursor_text_color ${base00}
        active_border_color ${base03}
        inactive_border_color ${base01}
        active_tab_background ${base00}
        active_tab_foreground ${base05}
        inactive_tab_background ${base01}
        inactive_tab_foreground ${base04}
        tab_bar_background ${base01}
        wayland_titlebar_color ${base00}
        macos_titlebar_color ${base00}

        # normal
        color0   ${base00}
        color1   ${red}
        color2   ${green}
        color3   ${yellow}
        color4   ${blue}
        color5   ${magenta}
        color6   ${cyan}
        color7   ${base02}

        # bright
        color8   ${base01}
        color9   ${bright-red}
        color10  ${bright-green}
        color11  ${bright-yellow}
        color12  ${bright-blue}
        color13  ${bright-magenta}
        color14  ${bright-cyan}
        color15  ${base04}

        # extended base16 colors
        color16  ${orange}
        color17  ${brown}
        color18  ${base01}
        color19  ${base03}
        color20  ${base04}
        color21  ${base06}
      '';

      keybindings = {
        # Splits
        "ctrl+shift+\\" = "launch --cwd=current --location=vsplit";
        "ctrl+\\" = "combine : launch --cwd=current --location=hsplit : layout_action bias 25";
        "ctrl+n" = "launch --cwd=current --location=vsplit";
        # Navigation with Alt + arrows
        "alt+left" = "neighboring_window left";
        "alt+right" = "neighboring_window right";
        "alt+up" = "neighboring_window up";
        "alt+down" = "neighboring_window down";
        # Navigation with Ctrl + Shift + {h, j, k, l}
        "ctrl+shift+h" = "neighboring_window left";
        "ctrl+shift+l" = "neighboring_window right";
        "ctrl+shift+k" = "neighboring_window up";
        "ctrl+shift+j" = "neighboring_window down";
      };
    };
  };
}
