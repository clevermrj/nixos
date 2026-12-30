# Shared by every machine. Only the hostname lives in hosts/<name>/default.nix.
{
  config,
  lib,
  pkgs,
  dwm-src,
  ...
}: {
  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "<put timezone here>";

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  nixpkgs.config.allowUnfree = true;
  nix.settings.experimental-features = ["nix-command" "flakes"];

  # Enable the X11 windowing system.
  services.displayManager.ly.enable = true;
  services.xserver.enable = true;
  services.xserver.windowManager.dwm = {
    enable = true;
    package = pkgs.dwm.overrideAttrs {
      src = dwm-src;
    };
  };
  services.picom = {
    enable = true;
    backend = "glx";
    vSync = true;
  };

  services.pipewire = {
    enable = true;
    pulse.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput = {
    enable = true;
    touchpad = {
      tapping = true;
      naturalScrolling = true;
      disableWhileTyping = true;
    };
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."<put username here>" = {
    isNormalUser = true;
    extraGroups = ["wheel"]; # Enable ‘sudo’ for the user.
    packages = with pkgs; [
      tree
    ];
  };

  programs.firefox.enable = true;

  # NAS
  fileSystems."/mnt/<put username here>/docs" = {
    device = "<put NAS IP here>:<put NFS export path here>";
    fsType = "nfs";
    options = [
      "nfsvers=4"
      "_netdev" # wait for the network before mounting
      "noauto" # don't mount at boot...
      "x-systemd.automount" # ...mount on first access instead
      "x-systemd.idle-timeout=600"
      "x-systemd.mount-timeout=10s" # don't hang if the NAS is unreachable
    ];
  };

  # ~/docs -> /mnt/<put username here>/docs (opening the link triggers the automount)
  systemd.tmpfiles.rules = [
    "L+ /home/<put username here>/docs - - - - /mnt/<put username here>/docs"
  ];

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.pathsToLink = ["/include"];
  environment.systemPackages = with pkgs; [
    vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    brightnessctl
    neovim
    blueman
    nfs-utils
    wiremix
    alacritty
    libx11.dev
    libxft.dev
    libxrender.dev
    xorgproto
    libxinerama.dev
    freetype.dev
    fontconfig.dev
    git
    xwallpaper
    xsetroot
    rofi
    xdg-utils
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  system.stateVersion = "26.11"; # Did you read the comment?
}
