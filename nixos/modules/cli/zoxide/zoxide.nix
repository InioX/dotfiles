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
  cfg = config.zenyte.cli.zoxide;
in {
  options.zenyte.cli.zoxide = {
    enable = mkBoolOpt false "Whether to enable zoxide.";
  };

  config = mkIf cfg.enable {
    programs.zoxide.enable = true;
    programs.zoxide.enableFishIntegration = true;
  };
}
