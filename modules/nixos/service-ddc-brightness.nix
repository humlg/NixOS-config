{ config, lib, pkgs, ... }:

let
  cfg = config.custom.ddc-brightness;
in
{
  options.custom.ddc-brightness = {
    enable = lib.mkEnableOption "external monitor brightness over DDC/CI: loads i2c-dev, gives the `i2c` group access to /dev/i2c-*, and puts ddcutil on PATH for Noctalia's ddcutil brightness backend";
  };

  config = lib.mkIf cfg.enable {
    hardware.i2c.enable = true;  # i2c-dev + `i2c` group + udev rule for /dev/i2c-*
    users.users.david.extraGroups = [ "i2c" ];
    environment.systemPackages = [ pkgs.ddcutil ];
  };
}
