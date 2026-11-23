{ config, lib, pkgs, ... }:

let
  cfg = config.bundles.photography;
in
{
  options.bundles.photography = {
    enable = lib.mkEnableOption "Photography and graphics applications bundle";
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      gimp
      inkscape
      darktable
      #rawtherapee  # disabled, see docs/maintenance.md #2
    ];

    # Installs gphoto2 + libgphoto2 udev rules (ID_GPHOTO2), so gvfs/Thunar
    # auto-detect PTP cameras as volumes.
    programs.gphoto2.enable = true;
  };
}
