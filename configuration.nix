# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running 'nixos-help').

{ config, pkgs, ... }:

let
  unstable = import <unstable> {};
in
{
  # ============================================================================
  # IMPORTS
  # ============================================================================
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  # ============================================================================
  # BOOT CONFIGURATION
  # ============================================================================

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.extraModulePackages = with config.boot.kernelPackages; [ v4l2loopback ];
  boot.kernelModules = [ "v4l2loopback" ];
  boot.extraModprobeConfig = ''
    options v4l2loopback devices=1 video\_nr=1 card\_label="OBS Cam" exclusive\_caps=1 max\_buffers=2 max\_width=1920 max\_height=1080
'';

  # ============================================================================
  # NETWORKING
  # ============================================================================
  networking.hostName = "Ganymede"; # Define your hostname.
  networking.networkmanager.enable = true;
  # Force good DNS resolution
  networking.nameservers = [ "1.1.1.1" "8.8.8.8" ];
  # Prevent resolvconf from interfering
  networking.resolvconf.enable = false;

  # Firewall configuration
  networking.firewall.allowedTCPPortRanges = [ { from = 1714; to = 6764; } ];
  networking.firewall.allowedUDPPortRanges = [ { from = 1714; to = 6764; } ];

  # ============================================================================
  # LOCALIZATION AND TIME
  # ============================================================================
  time.timeZone = "Asia/Kolkata";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # ============================================================================
  # DESKTOP ENVIRONMENT
  # ============================================================================
  # Enable the X11 windowing system
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment
  services.xserver.displayManager.gdm.enable = true;
  services.xserver.desktopManager.gnome.enable = true;

  # Exclude some GNOME packages
  environment.gnome.excludePackages = with pkgs; [
    nautilus
    epiphany
  ];

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable Hyprland
  programs.hyprland.enable = true;

  # ============================================================================
  # HARDWARE CONFIGURATION
  # ============================================================================
  # Commented out hardware.graphics configuration
    #hardware.graphics = {
    #  enable = true;
    #  enable32Bit = true;
    #  extraPackages = with pkgs; [ 
    #    intel-compute-runtime 
    #  ];
    #};


  # Audio configuration
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;
    extraConfig = {
      pipewire = {
        context.properties = {
          "default.clock.rate" = 48000;
          "default.clock.quantum" = 1024;
          "default.clock.min-quantum" = 1024;
          "default.clock.max-quantum" = 8192;
        };
      };
    };
  };

  # ============================================================================
  # USERS
  # ============================================================================
  users.users.kshiyo = {
    isNormalUser = true;
    description = "Kshiyo";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
      # thunderbird
    ];
  };

  # ============================================================================
  # PROGRAMS CONFIGURATION
  # ============================================================================
  programs.firefox.enable = false;
  programs.dconf.enable = true;
  programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };
  programs.thunar.enable = true;
  programs.thunar.plugins = with pkgs.xfce; [
    thunar-archive-plugin
    thunar-volman
  ];
  programs.xfconf.enable = true;

  # ============================================================================
  # SERVICES
  # ============================================================================
  services.avahi = {
    enable = true;
    publish.enable = true;
    publish.userServices = true;
  };
  services.blueman.enable = true;
  services.flatpak.enable = true;
  services.gvfs.enable = true; # Mount, trash, and other functionalities
  services.openssh.enable = true;
  services.power-profiles-daemon.enable = false;
  services.printing.enable = true;
  services.resolved.enable = true;
  services.tumbler.enable = true; # Thumbnail support for images
  services.usbmuxd.enable = true;
  # Enable MongoDB system service
  services.mongodb = {
    enable = true;
    package = pkgs.mongodb;
    # bind to localhost only for security
    bind_ip = "127.0.0.1"; 
    dbpath = "/var/lib/mongodb";
  };

  # ============================================================================
  # SECURITY AND AUTHENTICATION
  # ============================================================================
  security.polkit.enable = true;

  # Polkit GNOME authentication agent
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "default.target" ];
    after = [ "graphical-session-pre.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  # ============================================================================
  # UDEV RULES
  # ============================================================================
  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ATTR{idVendor}=="18d1", MODE="0666", GROUP="plugdev"
    SUBSYSTEM=="usb", ATTR{idVendor}=="04e8", MODE="0666", GROUP="plugdev"
    SUBSYSTEM=="usb", ATTR{idVendor}=="22d9", MODE="0666", GROUP="plugdev"
    SUBSYSTEM=="usb", ATTR{idVendor}=="2a70", MODE="0666", GROUP="plugdev"
    SUBSYSTEM=="usb", ATTR{idVendor}=="0bb4", MODE="0666", GROUP="plugdev"
    SUBSYSTEM=="usb", ATTR{idVendor}=="12d1", MODE="0666", GROUP="plugdev"
    SUBSYSTEM=="usb", ATTR{idVendor}=="2c3f", MODE="0666", GROUP="plugdev"
    KERNEL=="event0", MODE="644"
    KERNEL=="event1", MODE="644"
  '';

  # ============================================================================
  # SYSTEM CONFIGURATION
  # ============================================================================
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  

  # Qt configuration
  qt.enable = true;

  # Environment variables
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Flatpak setup
  system.activationScripts.flathub = ''
    flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  '';

  # Commented out configurations
  # virtualisation.waydroid.enable = true;
  # nixpkgs.config.permittedInsecurePackages = [
  #   "ventoy-gtk3-1.1.05"
  # ];

  # ============================================================================
  # SYSTEM PACKAGES 
  # ============================================================================
  environment.systemPackages = with pkgs; [
    adwaita-qt6
    android-studio
    android-tools
    bash
    bc
    blender
    btop
    cava
    cliphist
    code-cursor
    conda
    coreutils-full
    curl
    desktop-file-utils
    dfl-applications
    dig
    discord
    droidcam
    dpkg
    eww
    fastfetch
    ffmpeg
    findutils
    foliate
    gawk
    gcc
    gimp3
    git
    git-credential-manager
    gnome-tweaks
    gnumake
    gnupg
    gnused
    gnugrep
    grim
    grimblast
    hellwal
    htop
    hyprland-qt-support
    hyprlock
    hyprpicker
    hyprshade
    imagemagick
    jq
    kdePackages.kdeconnect-kde
    kdePackages.plasma-browser-integration
    kdePackages.qt5compat
    kdePackages.qt6ct
    killall
    kitty
    libimobiledevice
    libnotify
    libsForQt5.full
    libsForQt5.qt5ct
    libreoffice
    lm_sensors
    #mako
    material-design-icons
    material-icons
    material-symbols
    mongodb-tools
    mongosh
    mpv
    mpvpaper
    neovim
    ninja
    nwg-look
    nodejs_24
    obs-studio
    pavucontrol
    peazip
    perl
    playerctl
    polkit_gnome
    protonvpn-gui
    pulseaudio
    python313
    python313Packages.colorthief
    python313Packages.evdev
    #python313Packages.ninja
    python313Packages.pygobject3
    qadwaitadecorations-qt6
    rofi-file-browser
    rofi-wayland
    rofimoji
    satty
    scrcpy
    slurp
    socat
    spicetify-cli
    spotdl
    sshfs
    starship
    swww
    telegram-desktop
    tor-browser
    transmission_4-gtk
    tree
    unzip
    unar
    vesktop
    wineWow64Packages.waylandFull

    #============================UNSTABLE Packages==========================================================
    unstable.quickshell
    unstable.gccNGPackages_15.libstdcxx
    #=======================================================================================================

    util-linux
    v4l-utils
    vscode
    waybar
    wget
    wl-clipboard
    wl-gammarelay-rs
    wlogout
    yazi
    yewtube
    ytmdl
    zip
  ];

  # ============================================================================
  # FONTS (ALPHABETICALLY SORTED)
  # ============================================================================
  fonts.enableDefaultPackages = true;
  fonts.packages = with pkgs; [
    dina-font
    fira-code
    fira-code-symbols
    liberation_ttf
    mplus-outline-fonts.githubRelease
    nerd-fonts.daddy-time-mono
    nerd-fonts.iosevka
    nerd-fonts.jetbrains-mono
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-emoji
    proggyfonts
  ];

  programs.nix-ld = {
  enable = true;
  libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    zstd 
    curl
    openssl
    attr
    libssh
    bzip2
    libxml2
    acl
    libsodium
    util-linux
    xz
    systemd
    libGL
    mesa
  ];
};


  # ============================================================================
  # SYSTEM STATE VERSION
  # ============================================================================
  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It's perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?
}
