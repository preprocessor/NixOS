{
  tack.inputs.rls.url = "gh:onelocked/rls";

  modules.features.desktop = { packages', ... }: {
    hj.packages = [ packages'.rls ];
  };
}
