{
  config,
  pkgs,
  lib,
  default,
  ...
}:
with lib;
with lib.zenyte;
let
  cfg = config.zenyte.system.locale;
in {
  options.zenyte.system.locale = {
    enable = mkBoolOpt true "Whether to enable management of locales.";
    timeZone = mkOpt types.str none "The time zone used for system. (https://en.wikipedia.org/wiki/List_of_tz_database_time_zones)";
  };

  config = mkIf cfg.enable {
    time.timeZone = cfg.timeZone;

    i18n = let
      cs = "cs_CZ.UTF-8";
      en = "en_US.UTF-8";
      ru = "ru_RU.UTF-8";
    in {
      supportedLocales = [
        "${cs}/UTF-8"
        "${en}/UTF-8"
        "${ru}/UTF-8"
      ];
      defaultLocale = en;
      extraLocaleSettings = {
        LC_ADDRESS = cs;
        LC_IDENTIFICATION = cs;
        LC_MEASUREMENT = cs;
        LC_MONETARY = cs;
        LC_NAME = cs;
        LC_NUMERIC = cs;
        LC_PAPER = cs;
        LC_TELEPHONE = en;
        LC_TIME = en;
      };
    };
  };
}
