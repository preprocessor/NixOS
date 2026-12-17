{
  modules.host.ramiel = { wrapPackage, pkgs, ... }: {
    hj.packages = with pkgs; [
      worktrunk
      herdr
      (wrapPackage {
        package = omp;
        runtimePackages = [
          nodejs
          grim
        ];
      })

      (wrapPackage {
        package = opencode;
        runtimePackages = [
          nodejs
          grim
        ];
      })
    ];
  };
}
