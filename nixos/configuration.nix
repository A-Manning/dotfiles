# Common configuration
{
  git-checkout-remote,
  git-hook-deny-fixme,
  home-manager,
  pkgs,
  pkgs-unstable,
  system,
  vscode-extensions,
  ...
}:

{
  imports = [ home-manager.nixosModules.home-manager ];

  boot = {
    # Bootloader.
    loader = {
      systemd-boot = {
        enable = true;
        consoleMode = "max";
      };
      efi.canTouchEfiVariables = true;
    };

    # Enable support for exFAT, NTFS
    supportedFilesystems = [
      "apfs"
      "exfat"
      "ntfs"
    ];
  };

  environment = {
    # Needed for xdg desktop portals
    pathsToLink = [
      "/share/applications"
      "/share/xdg-desktop-portal"
    ];

    systemPackages = with pkgs; [
      exfat
      micro
      tmux
      wl-clipboard
      yubico-pam
    ];
  };

  fonts = {
    enableDefaultPackages = true;
    /*
      fontconfig = {
        defaultFonts = {
          serif = [ "Vazirmatn" "Ubuntu" ];
          sansSerif = [ "Vazirmatn" "Ubuntu" ];
          monospace = [ "Ubuntu" ];
        };
      };
    */
    packages = with pkgs; [
      fira
      fira-code
      font-awesome
      font-awesome_5
      font-awesome_6
      nerd-fonts.fira-code
      nerd-fonts.fira-mono
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
    ];
  };

  # needed for Ledger
  #groups.plugdev = {};

  hardware = {
    bluetooth.enable = true;

    # needed for wayland?
    graphics.enable = true;

    ledger.enable = true;
  };

  home-manager = {
    extraSpecialArgs = {
      inherit
        git-checkout-remote
        git-hook-deny-fixme
        pkgs-unstable
        system
        vscode-extensions
        ;
    };
    users.ash = ./ash-home;
  };

  # internationalization
  i18n = {
    defaultLocale = "en_US.UTF-8";

    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  networking = {
    enableIPv6 = false;
    firewall = {
      # Open port for wireguard
      allowedUDPPorts = [ 55603 ];
      # If packets are still dropped, they will show up in dmesg
      logReversePathDrops = true;
      # Wireguard trips rpfilter up
      extraCommands = ''
        ip46tables -t mangle -I nixos-fw-rpfilter -p udp -m udp --sport 55603 -j RETURN
        ip46tables -t mangle -I nixos-fw-rpfilter -p udp -m udp --dport 55603 -j RETURN
      '';
      extraStopCommands = ''
        ip46tables -t mangle -D nixos-fw-rpfilter -p udp -m udp --sport 55603 -j RETURN || true
        ip46tables -t mangle -D nixos-fw-rpfilter -p udp -m udp --dport 55603 -j RETURN || true
      '';
    };

    # Enable networking
    networkmanager.enable = true;

    # Configure network proxy if necessary
    #proxy.default = "http://user:password@proxy:port/";
    #proxy.noProxy = "127.0.0.1,localhost,internal.domain";

    # Enables wireless support via wpa_supplicant.
    #wireless.enable = true;
  };

  nix.settings = {
    # Enable Flakes
    experimental-features = [
      "nix-command"
      "flakes"
    ];

    # CUDA is very slow to build
    substituters = [ "https://cache.nixos-cuda.org" ];
    trusted-public-keys = [
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Enable programs
  programs = {
    #gnupg.agent = {
    #  enable = true;
    #  enableSSHSupport = true;
    #};

    #mtr.enable = true;

    # Needed for python/uv
    nix-ld.enable = true;

    steam.enable = true;

    sway = {
      enable = true;
      # User-facing tools are provided by Home Manager.
      extraPackages = with pkgs; [
        grim
        pulseaudio
        swayidle
        swaylock
      ];
      wrapperFeatures.gtk = true;
    };

    zsh.enable = true;
  };

  security = {
    pam.yubico = {
      enable = true;
      # debug = true;
      mode = "challenge-response";
      id = [ "18094515" ];
    };

    # Blacklist eMudhra certs
    pki.caCertificateBlacklist = [
      # "emSign ECC Root CA - G3"
      # NSS's label for Sectigo "AAA Certificate Services"
      "Comodo AAA Services root"
    ];

    # Required in order to enable sway in home-manager
    polkit.enable = true;

    rtkit.enable = true;
  };

  services = {
    # Enable bluetooth
    blueman.enable = true;

    # needed for sway?
    dbus.enable = true;

    # Enable the GNOME Desktop Environment.
    desktopManager.gnome.enable = true;

    displayManager = {
      gdm.enable = true;
      sessionPackages = [ pkgs.sway ];
    };

    # Enable sound with pipewire.
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # If you want to use JACK applications, uncomment this
      #jack.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
    };

    # Enable CUPS to print documents.
    printing.enable = true;

    pulseaudio.enable = false;

    # Needed for Udiskie
    udisks2.enable = true;

    xserver.enable = true;
  };

  # Set time zone.
  time.timeZone = "Asia/Taipei";

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.ash = {
    description = "Ash Manning";
    extraGroups = [
      "dialout"
      "input"
      "networkmanager"
      "plugdev"
      "uinput"
      "wheel"
      "video"
    ];
    isNormalUser = true;
    shell = pkgs.zsh;
  };

  # Enable docker
  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      data-root = "/home/ash/.local/share/docker-data-root";
    };
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };
}
