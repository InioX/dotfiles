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
  cfg = config.zenyte.presets.development;
in {
  options.zenyte.presets.development = {
    enable = mkBoolOpt false "Whether to enable the development suite.";
  };

  config = mkIf cfg.enable {
    zenyte.apps = {
      nvim = {
        enable = true;
      };
    };

    zenyte.cli = {
      git = enabled;
      zoxide = enabled;
      direnv = enabled;
      # tmux = enabled;
    };
  };
}
