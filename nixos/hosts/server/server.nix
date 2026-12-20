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

  services.xrdp = {
    enable = true;
    openFirewall = true;
    defaultWindowManager = "xfce4-session";
  };

  services.openssh = {
    enable = true;
    settings.PasswordAuthentication = true;
  };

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
  ];

  zenyte.services = {
    jellyfin = enabled;
  };

  zenyte.system.matugen = false;
  zenyte.system.defaultShell = pkgs.fish;
  zenyte.system.locale.timeZone = "Europe/Prague";

  nix.settings.trusted-users = ["root" "ini"];

  zenyte.cli = {
    starship = enabled;
    eza = enabled;
  };

  zenyte.presets.development = enabled;

  services.getty.autologinUser = "ini";
}
