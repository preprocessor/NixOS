# Custom completions for the hand-rolled aspect system in flake.nix.
# nib only auto-discovers flake-parts modules, so supply the top-level
# argument set that ./aspects modules receive from topEval and withSystem.
{ flake, root }:
let
  inputs = import (root + "/.tack");
  lib = inputs.nixpkgs.lib;

  systemOutputKeys = [
    "packages"
    "legacyPackages"
    "devShells"
    "checks"
    "apps"
    "formatter"
  ];

  systemInput =
    system: input:
    lib.genAttrs (lib.filter (key: input ? ${key} && input.${key} ? ${system}) systemOutputKeys) (
      key: input.${key}.${system}
    );

  rootPath = root;

  self = flake;

  withSystem =
    system: f:
    f rec {
      inherit
        self
        inputs
        system
        rootPath
        ;
      meta = inputs._meta;
      pkgs = inputs.nixpkgs.legacyPackages.${system};
      inputs' = lib.mapAttrs (_: systemInput system) inputs;
      self' = systemInput system self;
      packages' = lib.mapAttrs (
        inputName: projected:
        let
          packages = projected.packages or { };
          spec = packages.default or packages.${inputName} or { };
        in
        packages // spec
      ) inputs';
    };

  systemArgs = withSystem "x86_64-linux" (args: args);

  special = {
    inherit
      self
      inputs
      withSystem
      rootPath
      ;
  };

  topEval = lib.evalModules {
    specialArgs = special;
    modules =
      (lib.fileset.toList (
        lib.fileset.fileFilter (file: file.hasExt "nix" && !(lib.hasPrefix "_" file.name)) (
          root + "/aspects"
        )
      ))
      ++ [
        {
          options = {
            systems = lib.mkOption {
              type = lib.types.listOf lib.types.str;
              default = [ "x86_64-linux" ];
            };
            flake = lib.mkOption {
              type = lib.types.lazyAttrsOf lib.types.unspecified;
              default = { };
            };
            perSystem = lib.mkOption {
              type = lib.types.deferredModule;
              default = { };
            };
            debug = lib.mkOption {
              type = lib.types.bool;
              default = false;
              readOnly = true;
            };
          };
        }
      ];
  };

  wrapper = (import (root + "/aspects/core/wrapper.nix")) { inherit lib; };

  wrapPackage =
    (lib.evalModules {
      specialArgs = {
        pkgs = systemArgs.pkgs;
      };
      modules = [ wrapper.perSystem ];
    })._module.args.wrapPackage;
in
{
  # A singleton list keeps nib from mistaking the argument set for a
  # configuration just because it has `config` and `options` attributes.
  "aspects" = [
    {
      inherit (topEval) config options;
      inherit lib withSystem;
      inherit (topEval._module.args) extendModules mkScheme moduleType;
      inherit (systemArgs)
        self
        system
        inputs
        rootPath
        meta
        pkgs
        inputs'
        self'
        packages'
        ;
      inherit wrapPackage;
      specialArgs = special;
    }
  ];
}
