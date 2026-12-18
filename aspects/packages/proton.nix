{
  tack.inputs = {
    proton-ge = {
      url = "https://github.com/GloriousEggroll/proton-ge-custom/releases/download/{tag}/{tag}-x86_64.tar.gz";
      type = "fixed";
      unpack = "tarball";
      tag = "GE-Proton{version}";
      group = "gaming";
    };
    proton-cachyos = {
      url = "https://github.com/CachyOS/proton-cachyos/releases/download/{tag}/proton-cachyos-{version}-slr-x86_64_v3.tar.xz";
      type = "fixed";
      unpack = "tarball";
      tag = "cachyos-{version}-slr";
      group = "gaming";
    };
  };

  perSystem =
    {
      inputs,
      meta,
      pkgs,
      lib,
      ...
    }:
    let
      mkProton =
        {
          name ? "Proton-GE", # or Proton-CachyOS
          replace ? tag: "${tag}-x86_64",
        }:
        assert
          (lib.elem name [
            "Proton-GE"
            "Proton-CachyOS"
          ])
          || throw "mkProton Error: ${name} is not a valid Proton distribution";
        assert (builtins.isFunction replace) || throw "mkProton Error: Replace must be a function";
        let
          title = lib.toLower name;
        in
        pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
          pname = name;
          version = meta.${title}.version;

          src = inputs.${title};

          dontUnpack = true;
          dontConfigure = true;
          dontBuild = true;

          outputs = [
            "out"
            "steamcompattool"
          ];

          installPhase = ''
            # Make it impossible to add to an environment. You should use the appropriate NixOS option.
            # Also leave some breadcrumbs in the file.
            echo "${finalAttrs.pname} should not be installed into environments. Please use programs.steam.extraCompatPackages instead." > $out

            mkdir $steamcompattool
            ln -s $src/* $steamcompattool
            rm $steamcompattool/compatibilitytool.vdf
            cp $src/compatibilitytool.vdf $steamcompattool
          '';

          preFixup = ''
            substituteInPlace "$steamcompattool/compatibilitytool.vdf" \
              --replace-fail "${replace meta.${title}.tag}" "${name}-NIX"
          '';
        });
    in
    {
      packages.proton-ge = mkProton {
        name = "Proton-GE";
        replace = tag: "${tag}-x86_64";
      };

      packages.proton-caccyos = mkProton {
        name = "Proton-CachyOS";
        replace = tag: "proton-${tag}-x86_64_v3";
      };
    };
}
