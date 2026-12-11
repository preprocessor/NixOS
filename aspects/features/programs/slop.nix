{
  modules.host.ramiel = { wrapPackage, pkgs, ... }: {
    hj.packages = with pkgs; [
      worktrunk
      herdr
      (wrapPackage {
        package = opencode;
        runtimePackages = [
          nodejs
        ];
      })
    ];
  };
}
