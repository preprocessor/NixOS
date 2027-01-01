{ config, ... }:
{
  modules.configurations.ramiel = {
    user = "wyspr";
    stateVersion = "25.11";
    scheme = "amber";
    hardware = "desktop-pc";
    modules = with config.modules.features; [
      sudolessReboot
      kdeconnect
      bluetooth
      hyprland
      quickshell
      printing
      desktop
      gaming
      neovim
      godot
      comms
      btop
      yazi
      ncro
      rocm
      cli
    ];
  };
}
