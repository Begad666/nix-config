# Add your reusable NixOS modules to this directory, on their own file (https://nixos.wiki/wiki/Module).
# These should be stuff you would like to share with others, not your personal configurations.
{
  # Audio modules
  audio-pipewire = import ./audio/pipewire.nix;
  audio-pulseaudio = import ./audio/pulseaudio.nix;

  # Desktop environment modules
  desktop-gnome = import ./desktop/gnome.nix;
  desktop-plasma = import ./desktop/plasma.nix;
  desktop-hyprland = import ./desktop/hyprland.nix;

  # Service modules
  services-cloudflared = import ./services/cloudflared.nix;
  services-docker = import ./services/docker.nix;
  services-openssh = import ./services/openssh.nix;
  services-pds = import ./services/pds.nix;
  services-postgresql = import ./services/postgresql.nix;
  services-rustdesk = import ./services/rustdesk.nix;
  services-samba = import ./services/samba.nix;
  services-vikunja = import ./services/vikunja.nix;

  # Utility modules
  utils-i18n = import ./utils/i18n.nix;
  utils-intel-graphics = import ./utils/intel-graphics.nix;
  utils-nvidia = import ./utils/nvidia.nix;
  utils-secrets = import ./utils/secrets.nix;
  utils-persistence = import ./utils/persistence.nix;
  utils-users = import ./utils/users.nix;

  # Gaming modules
  gaming-discord = import ./gaming/discord.nix;
  gaming-steam = import ./gaming/steam.nix;
}
