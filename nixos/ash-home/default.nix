{ pkgs, ... }:

{
  imports = [
    ./programs
    ./services
    ./wayland.nix
  ];

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  fonts.fontconfig.enable = true;

  gtk = {
    enable = true;
    colorScheme = "dark";
    cursorTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
      size = 24;
    };
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
    gtk4 = {
      extraConfig = {
        gtk-application-prefer-dark-theme = 1;
      };
      theme = null;
    };
    /*
      iconTheme = {
        name = "Adwaita";
        package = pkgs.gnome.adwaita-icon-theme;
      };
    */
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
  };

  home = {
    packages = with pkgs; [
      appimage-run
      brightnessctl
      btop
      crosspipe
      discord
      gocryptfs
      google-chrome
      htop
      # provides neowofetch
      hyfetch
      jless
      jq
      libreoffice
      melonds
      mpv
      networkmanagerapplet
      nix-prefetch-git
      # needed in order for gpg keygen to work, see
      # https://discourse.nixos.org/t/cant-get-gnupg-to-work-no-pinentry/15373/36
      pinentry-curses
      pwvucontrol
      qbittorrent
      ripgrep
      rustup
      sshfs
      swaynotificationcenter
      telegram-desktop
      tree
      typst
      typstyle
      udiskie
      unzip
      wlr-randr
      wmenu
      wttrbar
    ];

    # Cursor
    pointerCursor = {
      enable = true;
      gtk.enable = true;
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
      size = 24;
      x11 = {
        enable = true;
        defaultCursor = "Adwaita";
      };
    };

    sessionVariables = {
      # NIXOS_OZONE_WL = "1";
      XCURSOR_SIZE = "24";
    };

    # The state version is required and should stay at the version you
    # originally installed.
    stateVersion = "23.05";
  };

  nixpkgs.config = {
    # Enable unfree packages for the user
    allowUnfree = true;
    # Enable CUDA support, needed for btop
    cudaSupport = true;
  };

  qt = {
    enable = true;
    platformTheme.name = "adwaita";
    style = {
      name = "adwaita-dark";
      package = pkgs.adwaita-qt;
    };
  };
}
