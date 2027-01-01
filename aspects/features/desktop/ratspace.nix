{
  tack.inputs.ratspace.url = "gh:orhun/ratspace";

  perSystem = { packages', ... }: {
    remotePackages.ratspace = packages'.ratspace.overrideAttrs {
      doCheck = false;
    };
  };

  modules.features.ratpsace = { self', ... }: {
    hj.packages = [ self'.packages.ratspace ];
  };
}
