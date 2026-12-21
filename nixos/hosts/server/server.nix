{
  config,
  pkgs,
  lib,
  ...
}:
with lib;
with lib.zenyte; {
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  services.tailscale = {
    enable = true;
    permitCertUid = "caddy";
  };

  services.vaultwarden = {
    enable = true;
    config = {
      DOMAIN = "https://server.tail650f8a.ts.net";
      ROCKET_ADDRESS = "127.0.0.1";
      ROCKET_PORT = 8222;
      SIGNUPS_ALLOWED = false;
    };
  };

  services.caddy = {
    enable = true;
    virtualHosts."server.tail650f8a.ts.net".extraConfig = ''
      reverse_proxy 127.0.0.1:8222
    '';
  };

  services.xrdp = {
    enable = true;
    openFirewall = false;
    defaultWindowManager = "xfce4-session";
  };

  services.openssh = {
    enable = true;
    openFirewall = false;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = ["ini"];
    };
  };

  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [22 3389];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "server";
  networking.networkmanager.enable = true;

  services.xserver.enable = true;

  services.xserver.displayManager.startx.enable = true;
  services.xserver.desktopManager.xfce.enable = true;

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    vim
    wget
    dix
  ];

  zenyte.services = {
    jellyfin = enabled;
  };

  zenyte.system.matugen = false;
  zenyte.system.defaultShell = pkgs.fish;
  zenyte.system.locale.timeZone = "Europe/Prague";

  nix.settings.trusted-users = ["root" "ini"];
  users.users.ini.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAAF1M07uu91FaIJasdsu/GjyTlFXWYRLqGBY08TILpC ini@laptop"
  ];

  zenyte.cli = {
    starship = enabled;
    eza = enabled;
  };

  zenyte.presets.development = enabled;

  services.getty.autologinUser = "ini";
}
