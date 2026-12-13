{ lib, config, ... }:

with lib;

{
  options.modules.services.rustdesk = {
    enable = mkOption {
      type = types.bool;
      default = false;
      description = "Enable RustDesk signal and relay servers";
    };
  };

  config = mkIf config.modules.services.rustdesk.enable {
    services.rustdesk-server = {
      enable = true;
      openFirewall = true;
      signal = {
        relayHosts = [ "localhost" ];
      };
      relay = {
        enable = true;
      };
    };
  };
}
