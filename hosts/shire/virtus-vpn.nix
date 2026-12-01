# WireGuard tunnel to virtus (my server), next to the Técnico VPN in vpn.nix.
# Split tunnel: only traffic to virtus' tunnel address (10.100.0.1) goes through it.
{ ... }:
{
  networking.hosts."10.100.0.1" = [ "trains.pt" ];
  networking.wireguard.interfaces.wg-virtus = {
    ips = [ "10.100.0.2/32" ];
    privateKeyFile = "/home/leo/wireguard-keys/virtus-vpn.key";

    peers = [
      {
        # virtus. Get its key with `sudo wg show wg0 public-key` on virtus.
        publicKey = "o4vuT0naEwM4bGAENagL2j9kAirlDlBRdxPJBSNM1k4=";
        # IP instead of a domain, so the tunnel starts at boot even before DNS works
        endpoint = "193.136.164.203:31820";
        allowedIPs = [ "10.100.0.1/32" ];
        persistentKeepalive = 25;
      }
    ];
  };
}
