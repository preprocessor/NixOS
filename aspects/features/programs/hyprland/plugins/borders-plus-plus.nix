{
  modules.features.desktop =
    { pkgs, ... }:
    {
      my.hyprland.plugins = {
        borders-plus-plus = pkgs.hyprlandPlugins.borders-plus-plus;
      };

      my.hyprland.lua.files."plugins/borders-plus-plus".content = /* lua */ ''
        hl.on("config.reloaded", function()
          if utils.is_plugin_loaded("borders-plus-plus") then
            hl.config({
              plugin = {
                borders_plus_plus = {
                  add_borders = 1,

                  col = {
                    border_1 = "rgb(000000)",
                  },

                  border_size_1 = 1,
                },
              },
            })
          end
        end)
      '';
    };
}
