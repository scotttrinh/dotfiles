{ config, lib, pkgs, ... }:
let
  cfg = config.linearmouse;
in
{
  options.linearmouse.enable = lib.mkEnableOption "LinearMouse config for the ELECOM Deft Pro";

  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      # LinearMouse watches this file and reloads when the symlink changes.
      home.file."Library/Application Support/linearmouse/linearmouse.json".source = ./linearmouse.json;
    }

    (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      # Start LinearMouse at login without relying on its SMAppService toggle.
      launchd.agents.linearmouse = {
        enable = true;
        waitForNixStore = true;
        config = {
          ProgramArguments = [ "/usr/bin/open" "-g" "/Applications/LinearMouse.app" ];
          RunAtLoad = true;
        };
      };
    })
  ]);
}
