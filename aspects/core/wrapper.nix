{ lib, ... }:
let
  # This module defines the options and the use of those options to make a wrapped package
  wrapperModule =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      options = {
        package = lib.mkOption {
          type = lib.types.package;
          description = "The package to wrap.";
        };

        linkedPackages = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = [ ];
          description = ''
            Additional packages to include in the output by symlinking them into the derivation root.

            This differs from runtimePackages, which links packages for use at runtime with the makeWrapper lib

            Note: As of writing, packages in linkedPackages do not inherit environment variables passed to the wrapper.
          '';
        };

        binName = lib.mkOption {
          type = lib.types.str;
          default = config.package.meta.mainProgram or (lib.getName config.package);
          description = "Name of the wrapped binary at $out/bin/<binName>.";
        };

        args = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Arguments to pass to the binary";
        };

        runCommand = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Run commands before the executable";
        };

        env = lib.mkOption {
          type =
            with lib.types;
            attrsOf (oneOf [
              str
              number
              bool
              path
            ]);
          default = { };
          description = "Environment variables to pass to the binary";
        };

        runtimePackages = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = [ ];
          description = "Packages to add to PATH at runtime";
        };

        files = lib.mkOption {
          type = lib.types.attrsOf (
            lib.types.submodule {
              options = {
                path = lib.mkOption {
                  type = lib.types.str;
                  description = "Path relative to the root of the output.";
                };

                file = lib.mkOption {
                  type = with lib.types; either str pathInStore;
                  description = ''
                    File or directory to add to the output.
                  '';
                };
              };
            }
          );

          default = { };
          description = ''
            Files or directories to add to the output.

            Strings are passed through passAsFile. Store paths are linked directly into the output.
          '';
        };

        aliases = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ ];
          description = "Aliases to the main binary.";
        };

        wrapper = lib.mkOption {
          type = lib.types.package;
          readOnly = true;
          description = "The built, wrapped derivation.";
        };
      };

      config = {
        wrapper =
          let
            inherit (config)
              package
              binName
              args
              env
              runtimePackages
              linkedPackages
              files
              aliases
              runCommand
              ;

            args' = args |> lib.concatMapStringsSep " " (v: "--add-flags ${lib.escapeShellArg v}");

            env' =
              env
              |> lib.concatMapAttrsStringSep " " (
                name: value: " --set ${lib.escapeShellArg name} ${lib.escapeShellArg (toString value)}"
              );

            runtimePackages' = lib.optionalString (
              runtimePackages != [ ]
            ) " --prefix PATH : ${lib.makeBinPath runtimePackages}";

            runCommand' = runCommand |> lib.concatMapStringsSep " " (v: " --run ${lib.escapeShellArg v}");

            wrapperArgs = "${args'}${env'}${runtimePackages'}${runCommand'}";

            mainBin = lib.escapeShellArg binName;

            # Name of the binary inside the source package before wrapping. When binName
            # renames it, the original name is removed below so it cannot shadow another
            # package's binary of the same name in a composed profile.
            upstreamMain = package.meta.mainProgram or (lib.getName package);

            # Each of the prime (') variables above are the correctly processed values for use with makeWrapper

            # Paths, derivations, and store-path strings are linked as symlinks; all other
            # strings are embedded via passAsFile as file contents.
            isSymlinkFile =
              file:
              !lib.isString file
              || (builtins.hasContext file && lib.hasPrefix builtins.storeDir file && !lib.hasInfix "\n" file);

            # Files passed as strings (content) get positional env names so public keys
            # cannot shadow derivation attributes or break Bash variable expansion.
            stringFiles =
              files
              |> lib.filterAttrs (_: { file, ... }: !isSymlinkFile file)
              |> lib.attrNames
              |> lib.imap0 (
                index: name:
                {
                  envName = "wrapperFile${toString index}";
                  path = files.${name}.path;
                  file = files.${name}.file;
                }
              );
            # Files to be symlinked from external paths
            symFiles = files |> lib.filterAttrs (_: { file, ... }: isSymlinkFile file);
            # I'm lazy
            catmap =
              f: x: (if lib.isAttrs x then lib.concatMapAttrsStringSep else lib.concatMapStringsSep) "\n" f x;
          in
          pkgs.runCommand "${package.name}-wrapper"
            (
              {
                passAsFile = map (f: f.envName) stringFiles;
                nativeBuildInputs = with pkgs; [
                  makeWrapper
                  lndir
                ];
                meta = removeAttrs (package.meta or { }) [ "outputsToInstall" ] // {
                  mainProgram = binName;
                };
              }
              // (
                stringFiles
                |> map (f: lib.nameValuePair f.envName f.file)
                |> lib.listToAttrs
              )
            )
            /* bash */ ''
              mkdir -p $out

              # Link the main package and any additional packages.
              ${[ package ] ++ linkedPackages |> catmap (pkg: "lndir -silent ${pkg} $out")}

              ${lib.optionalString (binName != upstreamMain) ''
                # binName renames the upstream main program; remove the original
                # binary and any existing target so the wrapper targets upstreamMain.
                rm -f "$out/bin/"${lib.escapeShellArg upstreamMain} "$out/bin/"${lib.escapeShellArg binName}
              ''}

              # Generate files with passAsFile
              ${
                stringFiles
                |> catmap (
                  { envName, path, ... }:
                  ''install -D "''$${envName}Path" "$out/"${lib.escapeShellArg path}''
                )
              }

              # Generate symlinks from external paths
              ${
                symFiles
                |> catmap (
                  _:
                  { path, file }:
                  ''
                    mkdir -p "$out/"${lib.escapeShellArg (lib.dirOf path)}
                    ln -sf ${lib.escapeShellArg file} "$out/"${lib.escapeShellArg path}
                  ''
                )
              }

              if [ ! -e "$out/bin/"${mainBin} ]; then
                makeWrapper ${lib.getExe' package upstreamMain} "$out/bin/"${mainBin} ${wrapperArgs}
              else
                wrapProgram "$out/bin/"${mainBin} ${wrapperArgs}
              fi

              ${aliases |> catmap (alias: "ln -sf \"$out/bin/\"${mainBin} \"$out/bin/\"${lib.escapeShellArg alias}")}
            '';
      };
    };

  wrapperUtils =
    { config, pkgs, ... }:
    {
      _module.args = {
        files =
          config.files
          |> lib.mapAttrs (
            _:
            { path, ... }:
            {
              # The files objects are always converted to strings, this is a bit of a hack to create a polymorphic type
              __toString = _: "${placeholder "out"}/${path}";

              dir = "${placeholder "out"}/${lib.dirOf path}";

              name = lib.baseNameOf path;
            }
          );

        wlib = rec {
          out = placeholder "out";
          generate = fmt: (fmt { }).generate;

          json = generate pkgs.formats.json;
          toml = generate pkgs.formats.toml;
          yaml = generate pkgs.formats.yaml;
          ini = generate pkgs.formats.ini;
        };
      };
    };

  wrap =
    pkgs: spec:
    let
      evaluation = lib.evalModules {
        modules = [
          wrapperModule
          wrapperUtils
          spec
        ];
        specialArgs = { inherit pkgs; };
      };
    in
    evaluation.config.wrapper;

  wrapModule =
    { pkgs, ... }:
    {
      _module.args.wrapPackage = wrap pkgs;
    };
in
{
  modules.core = wrapModule;
  perSystem = wrapModule;
}
