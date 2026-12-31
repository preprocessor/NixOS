{
  modules.features.desktop = { pkgs, ... }: {
    hj.packages = [
      pkgs.hunk
    ];

    my.lazygit.settings.git.diffRenderers = [
      {
        colorArg = "always";
        command = "hunk pager";
      }
      {
        colorArg = "always";
        command = "hunk pager --mode=split";
      }
    ];

    programs.git.config.pager = {
      diff = "hunk pager --mode=split";
      show = "hunk pager --mode=split";
      log = "hunk pager --mode=split";
    };
  };
}
