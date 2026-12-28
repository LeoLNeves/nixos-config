# rivendell: Raspberry Pi
{ modulesPath, inputs, username, host, pkgs, lib, ... }:
{
  imports = [
    (modulesPath + "/installer/sd-card/sd-image-aarch64.nix")
    ../../modules/common
    ./virtus-vpn.nix
    ./frigate.nix
  ];

  boot.extraModprobeConfig = ''
    options brcmfmac roamoff=1 feature_disable=0x82000
  '';
  hardware.firmware = lib.mkBefore [ pkgs.raspberrypiWirelessFirmware ];
  hardware.wirelessRegulatoryDatabase = true;
  boot.kernelParams = [ "cfg80211.ieee80211_regdom=PT" ];

  boot.kernelPackages =
    inputs.nixos-raspberrypi.packages.aarch64-linux.linuxPackages_rpi5;
  boot.initrd.allowMissingModules = true;
  boot.supportedFilesystems.zfs = lib.mkForce false;
  system.boot.loader.kernelFile = "Image";

  hardware.deviceTree.enable = true;
  hardware.deviceTree.filter = "bcm2712*-rpi-*.dtb";
  hardware.deviceTree.overlays = [{
    name = "enable-fan";
    dtboFile = pkgs.runCommand "enable-fan.dtbo" { nativeBuildInputs = [ pkgs.dtc ]; } ''
      dtc -@ -I dts -O dtb -o $out ${pkgs.writeText "enable-fan.dts" ''
        /dts-v1/;
        /plugin/;
	/ { compatible = "brcm,bcm2712", "brcm,bcm2712-d0"; };
        &fan { status = "okay"; };
        &rp1_pwm1 { status = "okay"; };
      ''}
    '';
  }];

  nix.settings.extra-substituters = [ "https://nixos-raspberrypi.cachix.org" ];
  nix.settings.extra-trusted-public-keys = [
    "nixos-raspberrypi.cachix.org-1:4iMO9LXa8BqhU+Rpg6LQKiGa2lsNh/j2oiYLNOQ5sPI="
  ];

  nixpkgs.hostPlatform = "aarch64-linux";
  networking.hostName = host;
  networking.networkmanager.enable = true;

  networking.networkmanager.wifi = {
    macAddress = "permanent";
    powersave = false;
  };
  networking.networkmanager.settings.connection."wifi-sec.pmf" = 1; # 1 = disabled

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = false;
  };

  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" ];
    openssh.authorizedKeys.keys = [ "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDMMw9d91MxgIrOfr5ucAJaIVUCBRog93x21SEbLlGOh leonardo.neves@tecnico.ulisboa.pt" ];
  };
  security.sudo.wheelNeedsPassword = false;
  nix.settings.trusted-users = [ username ];

  system.stateVersion = "27.05";
}
