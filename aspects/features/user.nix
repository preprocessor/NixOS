{
  modules.core =
    { constants, config, ... }:
    let
      inherit (constants) username;
    in
    {
      # users.mutableUsers = false;

      users.users.${username} = {
        description = username;
        isNormalUser = true;
        hashedPasswordFile = config.sops.secrets.user_password.path;
        extraGroups = [
          "networkmanager"
          "wheel"
        ];
      };
    };
}
