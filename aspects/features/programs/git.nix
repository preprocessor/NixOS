{
  modules.core = { pkgs, ... }: {
    hj.packages = [
      pkgs.gh
      pkgs.hunk
      pkgs.diffnav
    ];

    programs.git = {
      enable = true;
      config = {
        core = {
          editor = "$EDITOR";
          pager = "hunk pager";
          excludesfile = "${pkgs.writeText "gitignore-global" ''
            .direnv
            result*
          ''}";
        };
        merge = {
          conflictStyle = "zdiff3";
        };
        diff = {
          colorMoved = "default";
        };
        pager = {
          diff = "diffnav";
          show = "diffnav";
          log = "diffnav";
        };
        user.name = "preprocessor";
        user.email = "5649544+preprocessor@users.noreply.github.com";
        init.defaultBranch = "main";
        advice.objectNameWarning = false;
        pull.rebase = true;
      };
    };
  };
}
