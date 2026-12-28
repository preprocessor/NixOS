{
  tack.inputs.yazi-plugins = {
    url = "gh:yazi-rs/plugins";
    group = "yazi";
    type = "fetch";
  };

  modules.core =
    {
      inputs,
      meta,
      pkgs,
      lib,
      ...
    }:
    {
      my.yazi.plugins =
        lib.genAttrs
          [
            "toggle-pane"
            "piper"
            "chmod"
            "git"
            "compress"
            "smart-filter"
            "smart-enter"
          ]
          (
            pname:
            pkgs.yaziPlugins.mkYaziPlugin {
              inherit pname;
              version = meta.yazi-plugins.rev;
              src = "${inputs.yazi-plugins}/${pname}.yazi";
              postPatch = lib.concatStringsSep "\n" (
                lib.optional (pname == "compress") ''
                  substituteInPlace form.lua \
                    --replace-fail ':set("rounded")' ':set("plain")'
                ''
                # ++ lib.optional (pname == "piper") ''
                #   substituteInPlace main.lua \
                #     --replace-fail \
                #       'local s = table.concat(lines, ""):gsub("\t", string.rep(" ", rt.preview.tab_size))' \
                #       'local s = table.concat(lines, ""):gsub("\t", string.rep(" ", rt.preview.tab_size)):gsub("([\238-\239][\128-\191][\128-\191]) ", "%1\226\128\130"):gsub("([\240-\244][\128-\191][\128-\191][\128-\191]) ", "%1\226\128\130")'
                # ''
              );
            }
          );
    };
}
