# WireGuard tunnel from rivendell to virtus. Only 10.100.0.1 goes through it.
{ ... }:
{
  networking.wireguard.interfaces.wg-virtus = {
    ips = [ "10.100.0.4/32" ];
    privateKeyFile = "/var/secrets/wireguard/wg-virtus.key";
    generatePrivateKeyFile = true;

    peers = [{
      publicKey = "o4vuT0naEwM4bGAENagL2j9kAirlDlBRdxPJBSNM1k4=";
      endpoint = "193.136.164.203:31820";
      allowedIPs = [ "10.100.0.0/24" ];
      persistentKeepalive = 25;
    }];
  };
}
