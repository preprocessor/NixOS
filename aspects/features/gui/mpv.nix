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
      mkConf = lib.concatMapAttrsStringSep "\n" (
        name: value: "${name}=${value |> (if lib.isBool value then lib.boolToYesNo else toString)}"
      );

      mkInput = lib.concatMapAttrsStringSep "\n" (
        name: value:
        if lib.isList value then
          value |> lib.concatMapStringsSep "\n" (v: "${name} ${v}")
        else
          "${name} ${value}"
      );

      cfg = config.my.mpv;
      cfgi = config.my.mpvi;
    in
    {
      options.my = {
        mpv = {
          enable = lib.mkEnableOption "mpv";

          conf = lib.mkOption {
            default = { };
            type =
              with lib.types;
              attrsOf (oneOf [
                str
                bool
                int
                float
              ]);
          };

          input = lib.mkOption {
            default = { };
            type = with lib.types; attrsOf (either str (listOf str));
          };

          package = lib.mkOption {
            type = lib.types.package;
            default = wrapPackage (
              { files, ... }:
              {
                package = pkgs.mpv;
                env.MPV_HOME = files.mpv.dir;
                files = {
                  mpv = {
                    path = "config/mpv.conf";
                    file = "${mkConf cfg.conf}";
                  };
                  input = {
                    path = "config/input.conf";
                    file = "${mkInput cfg.input}";
                  };
                  scripts = {
                    path = "config/scripts";
                    file = "${
                      pkgs.symlinkJoin {
                        name = "mpv-scripts";
                        paths = with pkgs.mpvScripts; [
                          mpris
                          sponsorblock
                          modernz
                        ];
                      }
                    }/share/mpv/scripts";
                  };
                  fonts = {
                    path = "config/fonts";
                    file = "${pkgs.mpvScripts.modernz}/share/fonts/truetype";
                  };
                  modernz = {
                    path = "config/script-opts/modernz.conf";
                    file = lib.generators.toKeyValue { } {
                      download_path = "${config.hj.directory}/Videos/mpv";
                      osc_on_start = "no";
                      osc_on_seek = "no";
                      showonpause = "no";
                    };
                  };
                };
              }
            );
          };
        };

        mpvi = {
          enable = lib.mkEnableOption "mpvi";

          conf = lib.mkOption {
            default = { };
            type =
              with lib.types;
              attrsOf (oneOf [
                str
                bool
                int
                float
              ]);
          };

          input = lib.mkOption {
            default = { };
            type = with lib.types; attrsOf str;
          };

          package = lib.mkOption {
            type = lib.types.package;
            default = wrapPackage (
              { files, ... }:
              {
                package = pkgs.mpv;
                binName = "mpvi";
                env.MPV_HOME = files.mpv.dir;
                files = {
                  mpv = {
                    path = "config/mpv.conf";
                    file = "${mkConf cfgi.conf}";
                  };
                  input = {
                    path = "config/input.conf";
                    file = "${mkInput cfgi.input}";
                  };
                };
              }
            );
          };
        };
      };

      config = lib.mkMerge [
        (lib.mkIf cfg.enable {
          hj.packages = [ cfg.package ];

          my.xdg.desktopEntries."umpv".noDisplay = true;

          hj.xdg.mime-apps.default-applications =
            [
              "audio/aac"
              "audio/mpeg"
              "audio/ogg"
              "audio/opus"
              "audio/wav"
              "audio/webm"
              "audio/x-matroska"
              "video/mp2t"
              "video/mp4"
              "video/mpeg"
              "video/ogg"
              "video/webm"
              "video/x-flv"
              "video/x-matroska"
              "video/x-msvideo"
            ]
            |> map (mime: lib.nameValuePair mime [ "mpv.desktop" ])
            |> lib.listToAttrs;

          my.hyprland.windowrules.mpv = [
            {
              name = "mpv";
              match.class = "mpv";
              rules = {
                center = true;
                float = true;
              };
            }
          ];
        })

        (lib.mkIf cfgi.enable {
          hj.packages = [ cfgi.package ];

          hj.xdg.mime-apps.default-applications =
            [
              "image/bmp"
              "image/gif"
              "image/jpeg"
              "image/jpg"
              "image/png"
              "image/tiff"
              "image/vnd.microsoft.icon"
              "image/webp"
            ]
            |> map (mime: lib.nameValuePair mime [ "mpvi.desktop" ])
            |> lib.listToAttrs;

          my.xdg.desktopEntries."mpvi" = {
            name = "MPV Image Viewer";
            exec = "${cfgi.package}/bin/mpvi %U";
            noDisplay = true;
            icon = "mpv";
            mimeType = [
              "image/png"
              "image/jpeg"
              "image/jpg"
              "image/webp"
              "image/gif"
            ];
          };
        })
      ];
    };

  modules.features.desktop = { config, ... }: {
    my.mpvi = {
      enable = true;

      conf = {
        image-display-duration = "inf";
        loop-file = "inf";
        autofit = "x1200";
        osd-level = 0;
        window-dragging = false;
        osc = false;
        gpu-context = "auto";
        hwdec = "auto-copy";
        profile = "gpu-hq";
        vo = "gpu-next";
        gpu-api = "auto";
      };

      input = {
        "MBTN_LEFT" = "script-binding positioning/drag-to-pan";
        "WHEEL_UP" = "add video-zoom  0.1";
        "WHEEL_DOWN" = "add video-zoom -0.1";

        "k" = "add video-pan-y  0.01";
        "j" = "add video-pan-y -0.01";
        "h" = "add video-pan-x  0.01";
        "l" = "add video-pan-x -0.01";

        "Ctrl+r" = "set video-zoom 0 ; set video-pan-x 0 ; set video-pan-y 0";
      };
    };

    my.mpv = {
      enable = true;

      conf = {
        osd-duration = 500;
        osc = false;
        video-sync = "display-resample";
        interpolation = true;
        volume = 100;
        ao = "pipewire";
        audio-buffer = 0.1;
        audio-file-auto = "fuzzy";
        sub-auto = "fuzzy";
        sub-font = ''"Apple Color Emoji"'';
        gpu-context = "auto";
        hwdec = "auto-copy";
        profile = "gpu-hq";
        vo = "gpu-next";
        gpu-api = "auto";
        deband = true;
        wayland-edge-pixels-pointer = 0;
        wayland-edge-pixels-touch = 0;
        screenshot-format = "webp";
        screenshot-webp-lossless = true;
        screenshot-directory = "${config.hj.directory}/Pictures/Screenshots/mpv";
        screenshot-sw = true;
        input-default-bindings = true;
        ytdl-format = "bestvideo[height<=2160]+bestaudio/best[height<=2160]";
        autofit = "x1355";
      };

      input = {
        "MBTN_LEFT" = "cycle pause";
        "WHEEL_DOWN" = "add volume -1";
        "WHEEL_UP" = "add volume 1";
        "S" = "screenshot video";

        "h" = "no-osd seek -5 exact";
        "LEFT" = "no-osd seek -5 exact";
        "l" = "no-osd seek 5 exact";
        "RIGHT" = "no-osd seek 5 exact";
        "j" = "seek -30";
        "DOWN" = "seek -30";
        "k" = "seek 30";
        "UP" = "seek 30";

        "H" = "no-osd seek -1 exact";
        "Shift+LEFT" = "no-osd seek -1 exact";
        "L" = "no-osd seek 1 exact";
        "Shift+RIGHT" = "no-osd seek 1 exact";
        "J" = "seek -300";
        "Shift+DOWN" = "seek -300";
        "K" = "seek 300";
        "Shift+UP" = "seek 300";

        "Ctrl+LEFT" = "no-osd sub-seek -1";
        "Ctrl+h" = "no-osd sub-seek -1";
        "Ctrl+RIGHT" = "no-osd sub-seek 1";
        "Ctrl+l" = "no-osd sub-seek 1";
        "Ctrl+DOWN" = "add chapter -1";
        "Ctrl+j" = "add chapter -1";
        "Ctrl+UP" = "add chapter 1";
        "Ctrl+k" = "add chapter 1";

        "Alt+LEFT" = "frame-back-step";
        "Alt+h" = "frame-back-step";
        "Alt+RIGHT" = "frame-step";
        "Alt+l" = "frame-step";

        "PGUP" = "add chapter 1";
        "PGDWN" = "add chapter -1";

        "u" = "revert-seek";

        "Ctrl++" = "add sub-scale 0.1";
        "Ctrl+-" = "add sub-scale -0.1";
        "Ctrl+0" = "set sub-scale 0";

        "q" = [
          "quit"
          "{encode} quit 4"
        ];

        "Q" = "quit-watch-later";
        "p" = "cycle pause";
        "SPACE" = "cycle pause";
        "f" = "cycle fullscreen";

        "n" = "playlist-next";
        "N" = "playlist-prev";

        "o" = "show-progress";
        "O" = "script-binding stats/display-stats-toggle";

        "s" = "cycle sub";
        "v" = "cycle video";
        "a" = "cycle audio";
        "c" = "add panscan 0.1";
        "PLAY" = "cycle pause";
        "PAUSE" = "cycle pause";
        "PLAYPAUSE" = "cycle pause";
        "PLAYONLY" = "set pause no";
        "PAUSEONLY" = "set pause yes";
        "STOP" = "stop";
      };
    };
  };
}
