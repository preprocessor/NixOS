{
  tack.inputs.manix = {
    url = "gh:manic-systems/manix";
    group = "nix";
  };

  perSystem = { packages', ... }: {
    remotePackages = packages'.manix;
  };

  modules.host.ramiel = { self', ... }: {
    environment.systemPackages = [
      self'.packages.manix
    ];

    nix.package = self'.packages.manix;
  };
}
