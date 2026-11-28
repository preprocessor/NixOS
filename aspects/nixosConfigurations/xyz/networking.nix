{
  modules.host.xyz = {
    networking = {
      networkmanager.enable = false;
      useDHCP = false;
      defaultGateway = "147.93.176.1";
      enableIPv6 = false;

      interfaces."eth0" = {
        useDHCP = false;
        ipv4.addresses = [
          {
            address = "147.93.189.239";
            prefixLength = 20;
          }
        ];
      };
    };
  };
}
