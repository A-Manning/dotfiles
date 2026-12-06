{
  config,
  kmonad,
  kmonad-config,
  lib,
  pkgs,
  ...
}:

let
  # Make sure to use the correct Bus ID values for your system!
  amdgpuBusId = "PCI:198:0:0";
  nvidiaBusId = "PCI:1:0:0";
in
{
  imports = [
    ../../configuration.nix
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    kmonad.nixosModules.default
  ];

  boot = {
    extraModprobeConfig = ''
      options nouveau modeset=0
    '';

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

    # set zen kernel from unstable
    #kernelPackages = pkgs-unstable.linuxPackages_zen;
    kernelPackages = pkgs.linuxPackages_zen;
  };

  hardware = {
    # needed for wayland?
    graphics.extraPackages = with pkgs; [ rocmPackages.clr.icd ];

    # Use proprietary driver for nvidia GPU
    nvidia = {
      # Modesetting is required.
      modesetting.enable = true;
      # Must disable to get this to work on stable
      # https://discourse.nixos.org/t/nvidia-the-bane-of-my-existence/51524/3
      nvidiaSettings = false;
      open = true;

      package = config.boot.kernelPackages.nvidiaPackages.production;

      prime = {
        # Make sure to use the correct Bus ID values for your system!
        inherit amdgpuBusId nvidiaBusId;
        offload = {
          enable = true;
          enableOffloadCmd = true;
        };
      };
    };
  };

  networking.hostName = "ash-thinkpad-p16v";

  services = {
    kmonad = {
      enable = true;
      # package = import "${kmonad}/nix/nixos-module.nix";
      keyboards.builtin = {
        config = builtins.readFile kmonad-config;
        defcfg = {
          enable = true;
          fallthrough = true;
          # Disable compose key by setting to a key that does not exist
          compose.key = "f24";
        };
        device = "/dev/input/by-path/platform-i8042-serio-0-event-kbd";
      };
    };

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
    pipewire.wireplumber.extraConfig."51-audio-priorities" = {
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

    # Set up a udev rule to create named symlinks for the pci
    # paths.
    # This is necessary because wlroots splits the DRM_DEVICES
    # on `:`, which is part of the pci path.
    # Adapted from https://github.com/TLATER/dotfiles/blob/master/nixos-modules/nvidia/prime.nix
    udev.packages =
      let
        pciPath =
          xorgBusId:
          let
            components = lib.drop 1 (lib.splitString ":" xorgBusId);
            toHex = i: lib.toLower (lib.toHexString (lib.toInt i));

            domain = "0000"; # Apparently the domain is practically always set to 0000
            bus = lib.fixedWidthString 2 "0" (toHex (builtins.elemAt components 0));
            device = lib.fixedWidthString 2 "0" (toHex (builtins.elemAt components 1));
            function = builtins.elemAt components 2; # The function is supposedly a decimal number
          in
          "dri/by-path/pci-${domain}:${bus}:${device}.${function}-card";

        igpuPath = pciPath amdgpuBusId;
        dgpuPath = pciPath nvidiaBusId;
      in
      lib.singleton (
        pkgs.writeTextDir "lib/udev/rules.d/61-gpu-offload.rules" ''
          SYMLINK=="${igpuPath}", SYMLINK+="dri/igpu1"
          SYMLINK=="${dgpuPath}", SYMLINK+="dri/dgpu1"
        ''
      );

    xserver = {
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
}
