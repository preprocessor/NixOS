{
  modules.features.desktop =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      xdg.portal = {
        extraPortals = [ pkgs.xdg-desktop-portal-termfilechooser ];
        config.common = {
          "org.freedesktop.impl.portal.FileChooser" = lib.mkForce [
            "termfilechooser"
          ];
        };
      };

      hj.xdg.config.files =
        let
          yazi-wrapper = pkgs.writeShellScript "yazi-wrapper.sh" /* bash */ ''
            #!/usr/bin/env bash
            set -euo pipefail

            if [ "$6" -ge 4 ]; then
                set -x
            fi

            multiple="$1"
            directory="$2"
            save="$3"
            path="$4"
            out="$5"

            kitty="${lib.getExe config.my.kitty.package}"
            yazi="${lib.getExe config.my.yazi.package}"

            if [ "$save" = "1" ]; then
                export YAZI_CHOOSER_SAVE=1
                set -- --chooser-file="$out" "$path"
            elif [ "$directory" = "1" ]; then
                set -- --chooser-file="$out" --cwd-file="$out.1" "$path"
            elif [ "$multiple" = "1" ]; then
                set -- --chooser-file="$out" "$path"
            else
                set -- --chooser-file="$out" "$path"
            fi

            "$kitty" --app-id=FileChooser -e "$yazi" "$@"

            if [ "$directory" = "1" ]; then
                if [ ! -s "$out" ] && [ -s "$out.1" ]; then
                    cat "$out.1" > "$out"
                    rm "$out.1"
                else
                    rm "$out.1"
                fi
            fi
          '';
        in
        {
          "xdg-desktop-portal-termfilechooser/config".text = lib.generators.toINI { } {
            filechooser = {
              cmd = yazi-wrapper;
              default_dir = "${config.hj.directory}/Downloads";
              open_mode = "default";
              save_mode = "default";
              create_help_file = 1;
            };
          };
        };
    };
}
