# This is your system's configuration file.
# Use this to configure your system environment (it replaces /etc/nixos/configuration.nix)
{ inputs, outputs, lib, config, pkgs, ... }: {
  # You can import other NixOS modules here
  imports = [
    # If you want to use modules your own flake exports (from modules/nixos):
    # outputs.nixosModules.example

    # Or modules from other flakes (such as nixos-hardware):
    # inputs.hardware.nixosModules.common-cpu-amd
    # inputs.hardware.nixosModules.common-ssd

    # Import your generated (nixos-generate-config) hardware configuration
    ./hardware-configuration.nix
  ];

  # Enable custom modules
  modules = {
	  desktop.plasma.enable = true;
    audio.pipewire.enable = true;
    gaming.discord.stable = true;
	  gaming.discord.ptb = true;
	  gaming.discord.canary = true;
    gaming.steam.enable = true;
    services.cloudflared.enable = true;
    services.docker.enable = true;
    services.rustdesk.enable = true;
    services.openssh.enable = true;
    # services.postgresql.enable = true;
	  services.samba.enable = true;
    # services.vikunja.enable = true;
    utils.i18n.enable = true;
    utils.intel-graphics.enable = true;
    # utils.nvidia.enable = true;
    utils.secrets.enable = true;
    utils.users.begad.enable = true;
    utils.persistence = {
      enable = true;
      directories = [ "/data/coolify" "/data/public_share" ];
    };
  };

  nixpkgs = {
    # You can add overlays here
    overlays = [
      # Add overlays your own flake exports (from overlays and pkgs dir):
      outputs.overlays.additions
      outputs.overlays.modifications
      outputs.overlays.unstable-packages

      # You can also add overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default

      # Or define it inline, for example:
      # (final: prev: {
      #   hi = final.hello.overrideAttrs (oldAttrs: {
      #     patches = [ ./change-hello-to-hi.patch ];
      #   });
      # })
    ];
    # Configure your nixpkgs instance
    config = {
      # Disable if you don't want unfree packages
      allowUnfree = true;
    };
  };

  nix = let flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
  in {
    settings = {
      # Enable flakes and new 'nix' command
      experimental-features = "nix-command flakes";
      # Opinionated: disable global registry
      flake-registry = "";
      # Workaround for https://github.com/NixOS/nix/issues/9574
      nix-path = config.nix.nixPath;
    };
    # Opinionated: disable channels
    channel.enable = false;

    # Opinionated: make flake registry and nix path match flake inputs
    registry = lib.mapAttrs (_: flake: { inherit flake; }) flakeInputs;
    nixPath = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;
  };

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.zfs.forceImportRoot = false;

  networking.useDHCP = lib.mkDefault true;
  networking.hostName = "homelab";
  networking.hostId = "be392f4e";
  # TODO: migrate to systemd initrd
  boot.initrd.systemd.enable = false;
  boot.initrd.postDeviceCommands = ''
    mkdir -p /mnt/keys
    mount /dev/mapper/crypt-keys /mnt/keys
    echo "[initrd] postDeviceCommands done"
  '';
  boot.initrd.postMountCommands = ''
    umount /mnt/keys
    /sbin/cryptsetup close crypt-keys
    echo "[initrd] postMountCommands done"
  '';
  boot.initrd.luks.devices."crypt-keys" = {
    device = "/dev/disk/by-uuid/68b58f46-e2fa-45ed-8585-eb4fc826dd6a";
    bypassWorkqueues = true;
  };
  boot.initrd.luks.devices."crypt-nixos" = {
    device = "/dev/disk/by-uuid/3a538d1b-c8b1-42c3-8676-65f9455da504";
    bypassWorkqueues = true;
  };
  boot.initrd.luks.devices."crypt-swap" = {
    device = "/dev/disk/by-uuid/e5b4f2e9-9909-48fa-9b91-e31e38b546ff";
    bypassWorkqueues = true;
  };
  # Risky, but allows for hibernation with ZFS
  # boot.zfs.allowHibernation = true;
  # boot.kernelParams =
  #   [ "zfs.zfs_arc_max=4294967296" "resume=/dev/mapper/crypt-swap" ];
  boot.kernelParams = [ "zfs.zfs_arc_max=4294967296" ];

  fileSystems."/boot".options = [ "fmask=0077" "dmask=0077" "umask=0077" ];

  fileSystems."/persist".neededForBoot = true;

  services.displayManager.sddm.enable = lib.mkForce false;
  services.xserver.displayManager.startx.enable = true;

  # Enable networking
  networking.networkmanager.enable = true;

  environment.systemPackages = with pkgs; [ home-manager ];

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];

  sops.secrets.wg_home_private_key = {};
	networking.wireguard.interfaces.wg0 = {
    ips = [ "10.0.0.2/24" ];
    privateKeyFile = config.sops.secrets.wg_home_private_key.path;

    peers = [
      # {
      #   publicKey = "U9XjnbL6gNjCj9fuRGAiql9S2sIvZFvq5wyimJzdtTo=";

      #   endpoint = "vps.begad.net:51820";

      #   allowedIPs = [ "10.0.0.0/24" ];

      #   # CRITICAL FOR CGNAT: Send a keepalive packet every 25 seconds
      #   # to prevent the router from dropping the inbound NAT connection map.
      #   persistentKeepalive = 25;
      # }
    ];
  };

  programs.nix-ld.enable = true;

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "25.11";
}
