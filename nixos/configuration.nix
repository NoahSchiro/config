{ config, pkgs, ... }:

# This nifty little thing is basically a search engine in the command line
let
  search = pkgs.writeShellApplication {
    name = "search";
    runtimeInputs = with pkgs; [ ripgrep fzf bat neovim ];
    text = ''
      rga --line-number --no-heading . "''${1:-.}" \
        | fzf --delimiter : \
              --preview 'bat --color=always --highlight-line {2} {1}' \
              --bind 'enter:become(nvim +{2} {1})'
    '';
  };
in
{
  imports =
    [
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Allows perf recordings
  boot.kernel.sysctl = {
    "kernel.perf_event_paranoid" = 1;
  };

  # Define your hostname.
  networking.hostName = "nixos";

  # Enable networking
  networking.networkmanager.enable = true;

  # Enable VPN
  services.mullvad-vpn.enable = true;

  # Set your time zone.
  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS        = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT    = "en_US.UTF-8";
      LC_MONETARY       = "en_US.UTF-8";
      LC_NAME           = "en_US.UTF-8";
      LC_NUMERIC        = "en_US.UTF-8";
      LC_PAPER          = "en_US.UTF-8";
      LC_TELEPHONE      = "en_US.UTF-8";
      LC_TIME           = "en_US.UTF-8";
    };

    # Mandarin input
    inputMethod = {
      type = "fcitx5";
      enable = true;
      fcitx5.addons = with pkgs; [
        qt6Packages.fcitx5-chinese-addons
	fcitx5-gtk
      ];
    };
  };

  fonts = {
    packages = with pkgs; [
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
    ];
    fontconfig = {
      antialias = true;
      hinting = {
	enable = true;
	style = "slight";
      };
    };
  };

  # Set up docker daemon
  virtualisation.docker.enable = true;
  
  # Enable nvidia in general
  services.xserver.videoDrivers = [ "nvidia" ];

  # Enable nvidia in docker
  hardware.nvidia-container-toolkit.enable = true;

  hardware.nvidia = {
    ### NEEDED on laptop
    package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
    ### NEEDED on laptop
    #package = config.boot.kernelPackages.nvidiaPackages.stable;

    # Required for Wayland
    modesetting.enable = true;

    powerManagement.enable = false;
    powerManagement.finegrained = false;

    # Use the open source kernel module (only for Turing/Ampere+ i.e. RTX 20xx+)
    # Set to false if you have an older card
    open = false;

    # Enable the nvidia-settings utility
    nvidiaSettings = true;
  };

  # Enable OpenGL
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # For 32 bit apps (steam)
  };

  environment.sessionVariables = {
    # For Electron apps and others to use Wayland
    NIXOS_OZONE_WL = "1";

    XDG_CURRENT_DESKTOP = "sway";
    
    # Tell apps to use the NVIDIA card
    GBM_BACKEND = "nvidia-drm";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    
    # Sometimes needed for cursor rendering
    WLR_NO_HARDWARE_CURSORS = "1";

    # If using a compositor like sway that uses wlroots:
    WLR_RENDERER = "vulkan"; # optional

    # Make dark theme
    GTK_THEME = "Adwaita:dark";

    # Mandarin support
    GTK_IM_MODULE = "fcitx";
    QT_IM_MODULE = "fcitx";
    XMODIFIERS = "@im=fcitx";
    SDL_IM_MODULE = "fcitx";
    GLFW_IM_MODULE = "ibus";
  };

  environment.variables = {
    SSL_CERT_FILE = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
  };

  # Enable bluetooth
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;
  hardware.enableAllFirmware = true;

  programs.sway = {
    enable = false;
    #wrapperFeatures.gtk = true;
  };

  security.pam.services.swaylock = {};
  
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd 'dbus-run-session sway --unsupported-gpu'";
	user = "greeter";
      };
    };
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.noah = {
    isNormalUser = true;
    description = "Noah Schiro";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    packages = with pkgs; [];
  };

  qt = {
    enable = true;
    platformTheme = "gtk2";
    style = "gtk2";
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Something below needs electron and for
  # some reason it is insecure
  nixpkgs.config.permittedInsecurePackages = [
    "electron-39.8.10"
  ];

  # Needed for gnupg for some reason
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-curses;
  };

  # Needed for OBS capture
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    config.common.default = [ "wlr" ];
  };

  # Packages
  environment.systemPackages = with pkgs; [

    # GUI programs
    firefox
    libreoffice
    thunderbird
    bitwarden-desktop
    steam
    prismlauncher
    orca-slicer 
    freecad
    slack

    # Terminal programs
    ffmpeg_7
    sqlite
    gnupg
    mpv
    portaudio
    alacritty
    pi-coding-agent
    vim
    neovim
    wget
    mullvad
    wireguard-tools
    btop
    git
    git-lfs
    mdbook
    tree-sitter
    tree
    docker
    file
    zip
    unzip
    yt-dlp
    bluetuith
    qemu
    perf
    ripgrep
    search
    google-cloud-sdk
    awscli2

    # Random deps
    nvidia-container-toolkit

    # Programming languages
    cmake
    just
    nodejs_24
    rustup
    gcc
    gnumake
    python3
    uv
    go
    typst

    # Themes
    gnome-themes-extra
    gtk-engine-murrine
     
    # Desktop management stuff
    swayfx        # Tiling window manager
    swaylock      # Lock screen
    swayidle      # Idle time out
    swaybg        # Set background images
    waybar        # Status bar
    wofi          # Program launcher
    nemo          # File manager
    pavucontrol   # Sound
    brightnessctl # Brightness
    grim          # Screenshots
    slurp         # Screenshots
    obs-studio    # Screen recordings
    imv           # View images
  ];

  # Python needs to be able to link to various things
  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    stdenv.cc.cc.lib
    zlib
    libGL
    glib
    fontconfig
    freetype
    openssl
    portaudio
    openblas

    ### NEEDED on laptop
    cudaPackages_12.cudatoolkit
    cudaPackages_12.libcublas
    cudaPackages_12.cudnn
    ### NEEDED on laptop

    config.hardware.nvidia.package
  ];

  # Do not edit this line ever
  system.stateVersion = "25.11"; # Did you read the comment?
  # Nah for real, did you read the comment?
}
