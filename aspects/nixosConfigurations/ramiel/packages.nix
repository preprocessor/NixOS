{
  modules.host.ramiel =
    {
      packages',
      pkgs,
      ...
    }:
    {
      environment.systemPackages = with pkgs; [
        brightnessctl
        # wlsunset # or gammastep
      ];

      hj.packages =
        with pkgs;
        [
          trash-cli
          chafa
          croc
          gdmap # similar to WinDirStat
          cbonsai
          pipes-rs
          drift
          pond
          neo
        ]
        ++ (with packages'; [
          pixprint
          rsakura
        ]);
    };
}
