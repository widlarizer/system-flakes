{ config, pkgs, inputs, ... }:
let
in
{
  imports = [ # Include the results of the hardware scan.
    ./hardware-configuration.nix

  ];
  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  #boot.kernelModules = [ "nouveau" ];
  boot.kernelParams = [ "modprobe.blacklist=dvb_usb_rtl28xxu" ]; # blacklist this module
  boot.extraModprobeConfig = '' options bluetooth disable_ertm=1 '';
  boot.kernelPackages = pkgs.linuxPackages_latest;
  #boot.blacklistedKernelModules = [ "nvidia" "nvidia_uvm" "nvidia_drm" "nvidia_modeset" ];

  networking.hostName = "blahaj"; # Define your hostname.
  networking.networkmanager.enable = true;
  # Wake-on-LAN. Not networking.interfaces.*.wakeOnLan: its link file matches
  # OriginalName=enp5s0, but at boot the kernel name is eth0, so it never applies.
  # Match on MAC instead and keep the default naming policies from 99-default.link.
  systemd.network.links."40-enp5s0-wol" = {
    matchConfig.MACAddress = "a8:5e:45:e4:db:4a";
    linkConfig = {
      NamePolicy = "keep kernel database onboard slot path";
      AlternativeNamesPolicy = "database onboard slot path mac";
      MACAddressPolicy = "persistent";
      WakeOnLan = "magic";
    };
  };
  networking.firewall.allowedTCPPorts = [ 3923 ];

  # TODO this might be rly wrong
  networking.nameservers = [ "1.1.1.1" "9.9.9.9" ];
  # networking.networkmanager.dns = "none";

  networking.enableIPv6 = false;
  #services.nscd.enable = false;
  fileSystems."/mnt/Blue" = {
    device = "/dev/sda1";  # Replace with the actual device name (e.g., sda1)
    fsType = "ntfs";       # Replace with the file system type if different
    options = ["defaults" "uid=193" "gid=193"];
  };

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  users.users = let extraGroups = [ "wheel" "docker" "lxd" "libvirtd" "input" "plugdev" "adbusers" ];
  in {
    emil = {
      isNormalUser = true;
      inherit extraGroups;
    };
    adam = {
      isNormalUser = true;
      extraGroups = [ "input" ];
      # Empty password: local login without a prompt (never via SSH/su/sudo)
      hashedPassword = "";
    };
  };
  programs.chromium.defaultSearchProviderEnabled = false;

  system.stateVersion = "23.05";
}
