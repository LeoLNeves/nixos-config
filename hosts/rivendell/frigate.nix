{ pkgs, ... }:
let
  cam = s: "rtsp://admin:{FRIGATE_CAM_PASSWORD}@192.168.1.167:554/h264/ch01/${s}/av_stream";

  config = (pkgs.formats.yaml { }).generate "frigate.yml" {
    mqtt.enabled = false;
    detectors.cpu.type = "cpu";
    record.enabled = false;
    snapshots.enabled = false;
    birdseye.enabled = false;
    cameras.alpendre = {
      ffmpeg.inputs = [{
        path = cam "sub";
        input_args = "preset-rtsp-generic";
        roles = [ "detect" ];
      }];
      detect = { enabled = false; fps = 5; };
      motion.enabled = false;
      onvif = { host = "192.168.1.167"; port = 80; user = "admin"; password = "{FRIGATE_CAM_PASSWORD}"; };
    };
  };
in
{
  zramSwap.enable = true;
  virtualisation.oci-containers.backend = "podman";
  virtualisation.oci-containers.containers.frigate = {
    image = "ghcr.io/blakeblackshear/frigate:stable";
    environmentFiles = [ "/var/secrets/frigate.env" ];
    volumes = [ "/var/lib/frigate/config:/config" ];
    extraOptions = [
      "--network=host"
      "--shm-size=256m"
      "--tmpfs=/tmp/cache:size=256m"
      "--tmpfs=/media/frigate:size=256m"
    ];
  };

  systemd.services.podman-frigate.preStart = ''
    mkdir -p /var/lib/frigate/config
    install -m 600 ${config} /var/lib/frigate/config/config.yml
  '';

  networking.firewall.interfaces.wg-virtus.allowedTCPPorts = [ 8971 ];
}
