{
  config,
  pkgs,
  lib,
  ...
}: let
  cfg = config.modules.vpn;
  port = 51820;
  interfacePublicKey = "HSdq+ye77lpX8cRJY1Gp2+lrKMbSPaq9/M7OII1wFQc=";
  interfaceName = "wg0";
in {
  options.modules.vpn = {
    enable = lib.mkEnableOption "vpn";
  };

  config = lib.mkIf cfg.enable {
    networking = {
      firewall = {
        allowedUDPPorts = [port];
        trustedInterfaces = [interfaceName];
      };
      wg-quick.interfaces = {
        "${interfaceName}" = {
          autostart = false;
          address = ["10.10.10.3/32"];
          listenPort = port;
          privateKeyFile = config.sops.secrets."vpn/home_server/private_key".path;
          peers = [
            {
              publicKey = interfacePublicKey;
              presharedKeyFile = config.sops.secrets."vpn/home_server/preshared_key".path;
              endpoint = "maddux.dev:${toString port}";
              allowedIPs = ["0.0.0.0/0"];
              persistentKeepalive = 25;
            }
          ];
        };
      };
    };

    environment.systemPackages = with pkgs; [
      wireguard-tools
    ];
  };
}
