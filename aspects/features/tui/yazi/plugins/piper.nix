{
  modules.core =
    {
      config,
      packages',
      pkgs,
      lib,
      ...
    }:
    let
      inherit (lib) getExe;
    in
    {
      my.yazi.settings = {
        plugin.prepend_previewers =
          let
            bat = "${getExe config.my.bat.package} -n --color=always";
            qemu-img = lib.getExe' pkgs.qemu-utils "qemu-img";
          in
          [
            {
              mime = "text/*";
              run = ''piper -- ${bat} "$1"'';
            }
            {
              mime = "*/{xml,javascript,x-wine-extension-ini}";
              run = ''piper -- ${bat} "$1"'';
            }
            {
              url = "*.qcow2";
              run = ''piper -- ${qemu-img} info "$1" | ${bat} -l asa'';
            }
            {
              url = "*/";
              run = ''piper -- ${getExe packages'.rls} --tree-depth 3 --git --show-links --force-color "$1"'';
            }
            {
              url = "*.txt.gz";
              run = ''piper -- ${getExe pkgs.gzip} -dc "$1"'';
            }
          ];

        plugin.append_previewers = [
          {
            url = "*";
            run = ''piper -- ${getExe pkgs.hexyl} --border=none --terminal-width=$w "$1"'';
          }
        ];
      };
    };
}
