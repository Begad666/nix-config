{ config, lib, pkgs, ... }:

with lib;

{
  options.modules.utils.intel-graphics = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = "Enable Intel Graphics drivers and settings";
    };
  };

  config = mkIf config.modules.utils.intel-graphics.enable {
    # Enable OpenGL
    hardware.graphics = {
      enable = true;
      extraPackages = with pkgs; [
        intel-vaapi-driver
      ];
    };
    environment.sessionVariables = {
      LIBVA_DRIVER_NAME = "i965";
    };

    services.xserver.videoDrivers = [ "intel" ];
  };
}
