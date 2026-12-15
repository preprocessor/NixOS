{
  tack.inputs.creamlinux-installer = {
    url = "gh:Novattz/creamlinux-installer";
    type = "fetch";
    frozen = true;
  };

  modules.features.gaming = { inputs, pkgs, ... }: {
    hj.packages = [ (import inputs.creamlinux-installer { inherit pkgs; }) ];
  };
}
