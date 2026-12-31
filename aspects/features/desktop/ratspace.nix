{
  tack.inputs.ratspace.url = "gh:orhun/ratspace";

  perSystem = { packages', ... }: { remotePackages = { inherit (packages') ratspace; }; };

  modules.features.ratpsace = { self', ... }: {

  };
}
