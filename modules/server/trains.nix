# trains.nix: cheguei-primeiro (CP Passe Verde bot) on virtus.
# Builds the app from the `cheguei-primeiro` flake input and runs it on 127.0.0.1:3100.
# Caddy serves it as http://<hostName> only on the WireGuard address (hosts/virtus/vpn.nix),
# so it is never reachable from the internet.
#
# Once, by hand, on virtus (root-only, never in the Nix store):
#   sudo install -m 600 /dev/null /var/secrets/cheguei-primeiro.env
#   sudoedit /var/secrets/cheguei-primeiro.env      # CP_EMAIL=…  CP_PASSWORD=…  PASSE_VERDE_ID=…
#
# New app version:  nix flake update cheguei-primeiro, then rebuild virtus.
{ pkgs, lib, inputs, ... }:
let
  hostName = "virtus.vpn"; # TODO: the name you'll type (points at 10.100.0.1)
  tunnelIp = "10.100.0.1";        # virtus inside wg0
  port = 3100;                    # internal only
  nodejs = pkgs.nodejs_24;        # the app needs Node 24 (node:sqlite)

  app = pkgs.buildNpmPackage {
    pname = "cheguei-primeiro";
    version = "2.0.0";
    src = inputs.cheguei-primeiro;
    inherit nodejs;
    npmDepsHash = "sha256-ftvYZzWbKIeFkpXgJXii0m4bTC37c+iioOZi8x6SdAE=";
    env.NEXT_TELEMETRY_DISABLED = "1";
    nativeBuildInputs = [ pkgs.makeWrapper ];
    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/app $out/bin
      cp -r .next/standalone/. $out/share/app/
      cp -r .next/static $out/share/app/.next/static
      makeWrapper ${nodejs}/bin/node $out/bin/cheguei-primeiro --add-flags $out/share/app/server.js
      runHook postInstall
    '';
  };
in
{
  systemd.services.cheguei-primeiro = {
    description = "cheguei-primeiro (CP Passe Verde bot)";
    wantedBy = [ "multi-user.target" ];
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    environment = {
      NODE_ENV = "production";
      NEXT_TELEMETRY_DISABLED = "1";
      HOSTNAME = "127.0.0.1"; # only Caddy can reach it
      PORT = toString port;
      DATA_DIR = "/var/lib/cheguei-primeiro";
      TZ = "Europe/Lisbon";
    };
    serviceConfig = {
      ExecStart = "${app}/bin/cheguei-primeiro";
      EnvironmentFile = "/var/secrets/cheguei-primeiro.env";
      DynamicUser = true;                  # its own throwaway user
      StateDirectory = "cheguei-primeiro"; # /var/lib/cheguei-primeiro: database, CP session, logs
      Restart = "on-failure";
      KillMode = "mixed";                  # the app ignores a plain stop; this makes stopping reliable
      TimeoutStopSec = 10;
    };
  };

  # Caddy as receptionist: tunnel address, port 80 → the app
  services.caddy.virtualHosts."http://${tunnelIp}, http://${hostName}".extraConfig = ''
    bind ${tunnelIp}
    reverse_proxy 127.0.0.1:${toString port}
  '';
  # Caddy can only bind to 10.100.0.1 once the tunnel interface exists
  systemd.services.caddy = {
    after = [ "wireguard-wg0.service" ];
    wants = [ "wireguard-wg0.service" ];
  };
}
