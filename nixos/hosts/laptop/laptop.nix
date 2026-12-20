{
  config,
  pkgs,
  lib,
  ...
}:
with lib;
with lib.zenyte; {
  boot.supportedFilesystems = ["ntfs"];

  # virtualisation.waydroid.enable = true;

  # To fix dual booting clock issue
  time.hardwareClockInLocalTime = true;

  # Additional packages to install
  environment.systemPackages = with pkgs; [
    gh
    pavucontrol
    mpv
    ffmpeg
    remmina
  ];

  zenyte.home.extraOptions.programs.obs-studio.enable = true;

  zenyte.system.hosts.laptop = {
    variant = "dark";
    type = "scheme-neutral";
    wallpaper = let
      image = import ./wallpaper.nix;
    in
      zenyte.fetchImage image.url image.sha256;
  };

  zenyte.presets = {
    common = enabled;
    development = enabled;
    social = enabled;
    gaming = enabled;
  };

  zenyte.apps = {
    vesktop = enabled;
    motrix = enabled;
    libreoffice = disabled;
    obsidian = disabled;
    transmission = enabled;
    vlc = {
      enable = true;
      enableChromecast = true;
    };
    nvim = {
      withNeovide = true;
    };
  };

  zenyte.system = {
    android-tools = true;
    defaultShell = pkgs.fish;

    fonts.nerd-fonts = true;
    locale.timeZone = "Europe/Prague";
  };

  zenyte.cli.git = {
    email = "justimnix@gmail.com";
    name = "InioX";
  };

  zenyte.services = {
    syncthing = enabled;
    kdeconnect = enabled;
    # tlp = {
    # enable = false;
    # radeonDPM = true;
    # };
    # auto-cpufreq = {
    #   enable = true;
    # };
    # thermald.enable = true;
    flatpak = enabled;
    jellyfin = enabled;
  };

  zenyte.desktop = {
    # xfce.enable = true;
    # awesome.enable = true;
    # kde = enabled;
    hyprland = enabled;
    # niri = enabled;
  };

  zenyte.browsers = {
    brave = disabled;
    zen = enabled;

    firefox = {
      enable = true;
    };
  };
}
