# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ pkgs, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
  ];

  boot = {
    # blacklist noveau so that the proprietary drivers can be used instead
    blacklistedKernelModules = [ "nouveau" ];
    extraModprobeConfig = ''
      blacklist nouveau
      options nouveau modeset=0
    '';

    # Bootloader.
    loader = {
      systemd-boot = {
        enable = true;
        consoleMode = "max";
      };
      efi.canTouchEfiVariables = true;
    };

    initrd = {
      # Setup keyfile
      secrets = {
        "/crypto_keyfile.bin" = null;
      };

      # Enable swap on luks
      luks.devices."luks-032c699d-1f9f-43b0-bc40-a19552cf37fc" = {
        device = "/dev/disk/by-uuid/032c699d-1f9f-43b0-bc40-a19552cf37fc";
        keyFile = "/crypto_keyfile.bin";
      };
    };

    # Enable support for exFAT, NTFS
    supportedFilesystems = [
      "exfat"
      "ntfs"
    ];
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
    hostName = "ash-thinkpad-p16v"; # Define your hostname.
    # wireless.enable = true;  # Enables wireless support via wpa_supplicant.

    # Configure network proxy if necessary
    # proxy.default = "http://user:password@proxy:port/";
    # proxy.noProxy = "127.0.0.1,localhost,internal.domain";

    # Enable networking
    networkmanager.enable = true;
  };

  # Enable Flakes
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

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
      wrapperFeatures.gtk = true;
    };

    zsh.enable = true;
  };

  security = {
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

      # Audio output (sink) priorities.
      # Higher priority.session = preferred default sink.
      #
      #   2600  Laptop headphone port (sink only exists while headphones are plugged in)
      #   2500  Bluetooth (Sony WF-1000XM4; matches any bluez output)
      #   2400  Monitor speakers on DisplayPort 3 (HDMI3)
      #   2300  Other monitor speakers (only available while a monitor is connected)
      #   2200  Laptop speakers (Ryzen HD Audio Controller Speaker)
      #   2100  ThinkPad Thunderbolt 4 Dock headphone jack
      #         (jack presence is not detectable, so it is kept below everything
      #          else; pick it manually when dock headphones are used)
      #
      # HDMI/DP sinks with no monitor connected are "not available" and are
      # never chosen automatically, regardless of priority.
      #
      # Note: the GPU audio card can expose its outputs under UCM names
      # (HiFi__HDMI3__sink) or legacy names (hdmi-stereo-extra2 = HDMI3),
      # depending on which card profile ALSA/UCM provides; rules cover both.
      # The "~" patterns are prefix matches (trailing wildcard only).
      wireplumber.extraConfig."51-audio-priorities" = {
        "monitor.alsa.rules" = [
          {
            matches = [
              { "node.name" = "alsa_output.pci-0000_c6_00.6.HiFi__Headphones__sink"; }
            ];
            actions."update-props"."priority.session" = 2600;
          }
          # All monitor outputs on the GPU card (any naming scheme)
          {
            matches = [
              { "node.name" = "~alsa_output.pci-0000_c6_00.1."; }
            ];
            actions."update-props"."priority.session" = 2300;
          }
          # DisplayPort 3 monitor, UCM and legacy naming (later rules win)
          {
            matches = [
              { "node.name" = "~alsa_output.pci-0000_c6_00.1.HiFi__HDMI3"; }
            ];
            actions."update-props"."priority.session" = 2400;
          }
          {
            matches = [
              { "node.name" = "~alsa_output.pci-0000_c6_00.1.hdmi-stereo-extra2"; }
            ];
            actions."update-props"."priority.session" = 2400;
          }
          {
            matches = [
              { "node.name" = "~alsa_output.pci-0000_c6_00.6.HiFi__Speaker"; }
            ];
            actions."update-props"."priority.session" = 2200;
          }
          # Fallback if the analog card ever loses its UCM profile too
          {
            matches = [
              { "node.name" = "~alsa_output.pci-0000_c6_00.6.analog-stereo"; }
            ];
            actions."update-props"."priority.session" = 2200;
          }
          {
            matches = [
              { "node.name" = "~alsa_output.usb-Lenovo_ThinkPad_Thunderbolt_4_Dock_USB_Audio_"; }
            ];
            actions."update-props"."priority.session" = 2100;
          }
        ];
        "monitor.bluez.rules" = [
          {
            matches = [
              { "node.name" = "~bluez_output.*"; }
            ];
            actions."update-props"."priority.session" = 2500;
          }
        ];
      };
    };

    # Enable CUPS to print documents.
    printing.enable = true;

    pulseaudio.enable = false;

    xserver = {
      # Enable the X11 windowing system.
      enable = true;

      # Enable touchpad support (enabled default in most desktopManager).
      # libinput.enable = true;

      # Configure graphics drivers
      videoDrivers = [
        "amdgpu"
        "nvidia"
        "modesetting"
        "fbdev"
      ];

      # Configure keymap in X11
      xkb = {
        layout = "us";
        variant = "";
      };
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.05"; # Did you read the comment?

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
    packages = with pkgs; [
      firefox
    ];
    shell = pkgs.zsh;
  };
}
