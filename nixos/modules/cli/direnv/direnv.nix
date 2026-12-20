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
  cfg = config.zenyte.cli.direnv;
in {
  options.zenyte.cli.direnv = {
    enable = mkBoolOpt false "Whether to enable direnv.";
  };

  config = mkIf cfg.enable {
    zenyte.home.extraOptions.programs = {
      direnv = {
        enable = true;
        enableBashIntegration = true;
        enableFishIntegration = true;
        nix-direnv.enable = true;
      };
    };
  };
}
