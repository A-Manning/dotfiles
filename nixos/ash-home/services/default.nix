{ pkgs, ... }:

{
  imports = [
    ./kanshi.nix
  ];

  services = {
    avizo = {
      enable = true;
      settings = {
        default = {
          time = 1.5;
          y-offset = 0.4;
        };
      };
    };

    flameshot = {
      enable = true;
      settings = {
        General = {
          contrastOpacity = 188;
          savePath = "/home/ash/Pictures/Screenshots";
          filenamePattern = "%F %H-%M-%S";
        };
      };
    };

    # required in order for gpg keygen to work
    gpg-agent = {
      enable = true;
      pinentry.package = pkgs.pinentry-curses;
    };

    # Direnv wrapper
    lorri.enable = true;

    udiskie = {
      enable = true;
      tray = "always";
    };
  };
}
