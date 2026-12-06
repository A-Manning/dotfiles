{
  config,
  git-checkout-remote,
  git-hook-deny-fixme,
  lib,
  pkgs,
  system,
  vscode-extensions,
  waybar-style,
  ...
}:

let
  sway-config = import ./sway.nix { inherit lib pkgs; };
in
{
  # Enable unfree packages for the user
  nixpkgs.config.allowUnfree = true;
  # Enable CUDA support, needed for btop
  nixpkgs.config.cudaSupport = true;

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
    };
  };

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
      direnv
      discord
      fira
      fira-code
      flameshot
      font-awesome
      font-awesome_5
      font-awesome_6
      gocryptfs
      google-chrome
      htop
      # provides neowofetch
      hyfetch
      jless
      jq
      kanshi
      libreoffice
      melonds
      mpv
      networkmanagerapplet
      nix-prefetch-git
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-cjk-serif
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
      xdg-desktop-portal
      zstd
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
  };

  programs = {
    direnv = {
      enable = true;
      enableZshIntegration = true;
    };

    foot = {
      enable = true;
      settings = {
        main = {
          dpi-aware = "yes";
        };
        colors = {
          alpha = 0.95;
        };
      };
    };

    git = {
      enable = true;
      hooks = {
        pre-commit = git-hook-deny-fixme;
      };
      includes = [
        {
          condition = "gitdir:~/Dev/";
          path = "~/Dev/.gitconfig";
        }
      ];
      settings = {
        alias = {
          checkout-remote = "!${git-checkout-remote}";
          commit-utc = "!git commit --date=\"$(date --utc +%Y-%m-%dT%H:%M:%S%z)\"";
          rebase-ic = "-c core.editor='codium -n --wait' rebase -i";
        };
        core = {
          sshCommand = "ssh -i ~/.ssh/github/a-manning_ed25519_sk";
        };
        merge = {
          renameLimit = 4096;
        };
        user.name = "Ash Manning";
      };
    };

    gpg = {
      enable = true;
      homedir = "${config.xdg.dataHome}/gnupg";
    };

    micro = {
      enable = true;
      settings = {
        colorscheme = "dukeubuntu-tc";
        eofnewline = false;
        fastdirty = true;
        tabstospaces = true;
      };
    };

    nushell = {
      enable = true;
      # Needed because `home.stateVersion` is less than "26.11", which is when
      # `true` became the default.
      loadSessionVariables = true;
    };

    opencode = {
      context = ''
        # Searching

        For file-content searches, use the built-in `grep` tool or ripgrep
        (`rg`) with its default ignore handling. Do not invoke GNU `grep`,
        `egrep`, or `fgrep`. Respect `.gitignore` and `.git/info/exclude`;
        do not disable ignore rules unless explicitly requested.
      '';
      cli = {
        attention = {
          notifications = true;
          sound = true;
        };
        keybinds = {
          "input.buffer.end" = "none";
          "input.buffer.home" = "none";
          "input.line.end" = "end";
          "input.line.home" = "home";
          "input.select.buffer.end" = "none";
          "input.select.buffer.home" = "none";
          "input.select.line.end" = "none";
          "input.select.line.home" = "none";
          "session.first" = "none";
          "session.last" = "none";
        };
        prompt = {
          paste = "full";
        };
        terminal.copy = "manual";
      };
      enable = true;
      mutableSettings = true;
      settings = {
        autoupdate = false;
        permissions = [
          {
            action = "shell";
            resource = "grep *";
            effect = "deny";
          }
          {
            action = "shell";
            resource = "egrep *";
            effect = "deny";
          }
          {
            action = "shell";
            resource = "fgrep *";
            effect = "deny";
          }
        ];
        permission = {
          "*" = "ask";
          edit = {
            "local/**" = "deny";
            "**/local/**" = "deny";
          };
          read = {
            "local/**" = "deny";
            "**/local/**" = "deny";
          };
        };
        plugin = [
          "${pkgs.opencode-claude-auth}/lib/node_modules/opencode-claude-auth"
        ];
        provider = {
          openrouter = {
            models = {
              "google/gemini-4-neon" = {
                options = {
                  provider = {
                    only = [ "google-vertex/global" ];
                    allow_fallbacks = false;
                  };
                };
              };
              "moonshotai/kimi-k3" = {
                options = {
                  provider = {
                    only = [ "wafer/us" ];
                    allow_fallbacks = false;
                  };
                };
              };
              "moonshotai/kimi-k3.1-pro" = {
                options = {
                  provider = {
                    only = [
                      "morph/fp8"
                      "wafer/us"
                    ];
                    allow_fallbacks = false;
                  };
                };
              };
              "xiaomi/mimo-v2.6-flash" = {
                options = {
                  provider = {
                    only = [ "deepinfra/fp8" ];
                    allow_fallbacks = false;
                  };
                };
              };
              "xiaomi/mimo-v2.6-pro" = {
                options = {
                  provider = {
                    only = [ "deepinfra/fp8" ];
                    allow_fallbacks = false;
                  };
                };
              };
              "z-ai/glm-5.3" = {
                options = {
                  provider = {
                    only = [ "sail-research/us" ];
                    allow_fallbacks = false;
                  };
                };
              };
            };
          };
          vercel = {
            models = {
              "moonshotai/kimi-k3.1-pro" = {
                options = {
                  order = [ "token-pass" ];
                };
              };
            };
          };
        };
      };
    };

    vscodium = {
      enable = true;
      mutableExtensionsDir = false;
      profiles.default = {
        extensions =
          let
            vscode-marketplace = vscode-extensions.extensions.${system}.vscode-marketplace;
          in
          [
            vscode-marketplace."2gua".rainbow-brackets
            vscode-marketplace.alefragnani.bookmarks
            vscode-marketplace.bbenoist.nix
            vscode-marketplace.canadaduane.vscode-kmonad
            vscode-marketplace.fstarlang.fstar-vscode-assistant
            vscode-marketplace.golang.go
            vscode-marketplace.juanblanco.solidity
            vscode-marketplace.max-ss.cyberpunk
            vscode-marketplace.myriad-dreamin.tinymist
            vscode-marketplace.peterj.proto
            vscode-marketplace.rust-lang.rust-analyzer
            vscode-marketplace.tamasfe.even-better-toml
            vscode-marketplace.thenuprojectcontributors.vscode-nushell-lang
            vscode-marketplace.tomoki1207.pdf
          ];
        keybindings = [
          # Disable search bar in file explorer
          {
            key = "ctrl+f";
            command = "-actions.find";
            when = "editorFocus || editorIsOpen";
          }
          # Ctrl + Down to insert cursor below,
          # Ctrl + Shift + Down to move line/selection down
          {
            key = "ctrl+shift+down";
            command = "-editor.action.insertCursorBelow";
            when = "editorTextFocus";
          }
          {
            key = "ctrl+down";
            command = "editor.action.insertCursorBelow";
            when = "editorTextFocus";
          }
          {
            key = "alt+down";
            command = "-editor.action.moveLinesDownAction";
            when = "editorTextFocus && !editorReadonly";
          }
          {
            key = "ctrl+shift+down";
            command = "editor.action.moveLinesDownAction";
            when = "editorTextFocus && !editorReadonly";
          }
          # Enable search bar outside of file explorer
          {
            key = "ctrl+f";
            command = "actions.find";
          }
          {
            key = "ctrl+shift+f";
            command = "-workbench.action.findInFiles";
          }
          # Ctrl + Up to insert cursor above,
          # Ctrl + Shift + Up to move line/selection up
          {
            key = "ctrl+shift+up";
            command = "-editor.action.insertCursorAbove";
            when = "editorTextFocus";
          }
          {
            key = "ctrl+up";
            command = "editor.action.insertCursorAbove";
            when = "editorTextFocus";
          }
          {
            key = "alt+up";
            command = "-editor.action.moveLinesUpAction";
            when = "editorTextFocus && !editorReadonly";
          }
          {
            key = "ctrl+shift+up";
            command = "editor.action.moveLinesUpAction";
            when = "editorTextFocus && !editorReadonly";
          }
        ];
        userSettings = {
          "editor.fontFamily" = "'Fira Code', 'Font Awesome 6 Free', 'FiraCode Nerd Font'";
          "editor.fontLigatures" = true;
          "editor.fontSize" = 16;
          "editor.rulers" = [ 79 ];
          "files.insertFinalNewline" = true;
          "rust-analyzer.imports.merge.glob" = false;
          "rust-analyzer.inlayHints.chainingHints.enable" = false;
          "rust-analyzer.inlayHints.parameterHints.enable" = false;
          "rust-analyzer.inlayHints.typeHints.enable" = false;
          "rust-analyzer.procMacro.enable" = false;
          "rust-analyzer.server.path" = "/home/ash/.nix-profile/bin/rust-analyzer";
          # Some issues with fontconfig
          "typst-lsp.exportPdf" = "never";
          "window.customTitleBarVisibility" = "never";
          "window.commandCenter" = false;
          "window.menuBarVisibility" = "toggle";
          "window.titleBarStyle" = "native";
          "workbench.colorTheme" = "Activate UMBRA protocol";
          "[markdown]" = {
            "editor.wordWrap" = "wordWrapColumn";
          };
        };
      };
    };

    waybar = {
      enable = true;
      settings = {
        mainBar = {
          battery = {
            format-charging-healthy = "󱊦 {capacity}%";
            format-charging-early-warning = "󱊥 {capacity}%";
            format-charging-warning = "󱊤 {capacity}%";
            format-charging-critical = "󰢟 {capacity}%";
            format-discharging-healthy = "󱊣 {capacity}%";
            format-discharging-early-warning = "󱊢 {capacity}%";
            format-discharging-warning = "󱊡 {capacity}%";
            format-discharging-critical = "󱃍 {capacity}%";
            format-plugged = " {capacity}%";
            format-full = " 100%";
            states = {
              healthy = 100;
              early-warning = 45;
              warning = 30;
              critical = 15;
            };
          };
          clock = {
            actions = {
              on-click-backward = "tz_down";
              on-click-forward = "tz_up";
              on-click-right = "mode";
              on-scroll-down = "shift_down";
              on-scroll-up = "shift_up";
            };
            calendar = {
              mode = "year";
              mode-mon-col = 2;
              weeks-pos = "right";
              on-scroll = 1;
              on-click-right = "mode";
              format = {
                days = "<span color='#ecc6d9'><b>{}</b></span>";
                months = "<span color='#ffead3'><b>{}</b></span>";
                today = "<span color='#ff6699'><b>{}</b></span>";
                weekdays = "<span color='#ffcc66'><b>{}</b></span>";
                weeks = "<span color='#99ffdd'><b>W{}</b></span>";
              };
            };
            format = "{:%H:%M:%S}";
            interval = 1;
            tooltip-format = "<tt><small>{calendar}</small></tt>";
          };
          "custom/weather" = {
            exec = "wttrbar --location Taipei";
            format = "{}°C";
            return-type = "json";
          };
          "temperature#cpu" = {
            format = " {temperatureC}°C";
            hwmon-path = "/sys/class/hwmon/hwmon4/temp1_input";
          };
          "temperature#gpu" = {
            format = "󰢮 {temperatureC}°C";
            hwmon-path = "/sys/class/hwmon/hwmon8/temp1_input";
          };
          "temperature#nvme1" = {
            format = " {temperatureC}°C";
            hwmon-path = "/sys/class/hwmon/hwmon0/temp1_input";
          };
          tray = {
            reverse-direction = true;
            spacing = 8;
          };
          wireplumber = {
            format = " {volume}%";
            format-muted = " MUTE";
            on-click = "crosspipe";
            on-click-right = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          };
          layer = "bottom";
          modules-left = [ "sway/workspaces" ];
          # modules-center = [ "temperature" ];
          modules-right = [
            "temperature#cpu"
            "temperature#nvme1"
            "wireplumber"
            "battery"
            "tray"
            "custom/weather"
            "clock"
          ];
          position = "bottom";
          "sway/workspaces" = {
            disable-scroll = true;
            # all-outputs = true;
          };
        };
      };
      style = builtins.readFile waybar-style;
    };

    wezterm = {
      enable = true;
      extraConfig = ''
        return {
          color_scheme = "Tokyo Night",
          disable_default_key_bindings = true,
          font = wezterm.font 'Fira Mono',
          hide_tab_bar_if_only_one_tab = true,
          keys = {
            {
              key = 'C',
              mods = 'SHIFT|CTRL',
              action = wezterm.action.CopyTo 'Clipboard'
            },
            {
              key = 'T',
              mods = 'CTRL',
              action = wezterm.action.SpawnTab 'CurrentPaneDomain',
            },
            {
              key = 'V',
              mods = 'CTRL',
              action = wezterm.action.PasteFrom 'Clipboard'
            },
            {
              key = 'V',
              mods = 'SHIFT|CTRL',
              action = wezterm.action.PasteFrom 'Clipboard'
            },
          },
          window_background_opacity = 0.95,
          window_padding = {
            left = 2,
            right = 2,
            top = 0,
            bottom = 0,
          }

        }
      '';
    };

    zsh = {
      enable = true;
      history = {
        saveNoDups = true;
        size = 100000;
      };
      initContent = ''
        setopt hist_ignore_space

        # un-alias unwanted aliases from oh-my-zsh's git plugin
        unalias gsta
      '';
      oh-my-zsh = {
        enable = true;
        plugins = [
          "git"
          "per-directory-history"
        ];
        theme = "robbyrussell";
      };
      shellAliases = {
        gdiff = "git diff";
        glfm = "git ls-files --modified";
        glfu = "git ls-files --others --exclude-standard";
        gpt = "git push --tags";
        gpush = "git push";
        gstat = "git status";
        r = "echo \"This command has been unset in \\`~/.zshrc\\`.\"";
      };
      shellGlobalAliases = {
        ga = "git add";
      };
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "adwaita";
    style = {
      name = "adwaita-dark";
      package = pkgs.adwaita-qt;
    };
  };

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

    kanshi = {
      enable = true;
      settings =
        let
          # Get the output name for the BenQ RD280U
          get_benq_output_name_cmd =
            "swaymsg -t get_outputs --raw | "
            + "jq '.[] | "
            + "select((.make == \"BNQ BenQ\") and (.model == \"RD280U\")) | "
            + ".name'";
          # Move workspace to output
          move_workspace_cmd =
            workspace: output: "swaymsg '[workspace=\"^${workspace}$\"]' move workspace to output ${output}";
          # Move workspace to BenQ RD280U
          move_workspace_benq_cmd =
            workspace:
            "BENQ_OUTPUT_NAME=$(${get_benq_output_name_cmd}); "
            + move_workspace_cmd workspace "$BENQ_OUTPUT_NAME";
        in
        [
          {
            profile = {
              exec = [
                (move_workspace_benq_cmd "1")
                (move_workspace_benq_cmd "2")
                (move_workspace_benq_cmd "3")
                (move_workspace_benq_cmd "4")
                (move_workspace_benq_cmd "5")
              ];
              name = "docked";
              outputs = [
                {
                  criteria = "eDP-1";
                  status = "enable";
                }
                {
                  criteria = "BNQ BenQ RD280U PBR0002701Q";
                  position = "1920,0";
                  scale = 1.5;
                  status = "enable";
                }
                {
                  criteria = "AOC U28P2G6B PDRMAJA003160";
                  position = "4480,0";
                  scale = 1.5;
                  status = "disable";
                }
              ];
            };
          }
          {
            profile = {
              exec = [
                (move_workspace_benq_cmd "1")
                (move_workspace_benq_cmd "2")
                (move_workspace_benq_cmd "3")
                (move_workspace_benq_cmd "4")
                (move_workspace_benq_cmd "5")
              ];
              name = "docked-single";
              outputs = [
                {
                  criteria = "eDP-1";
                  status = "enable";
                }
                {
                  criteria = "BNQ BenQ RD280U PBR0002701Q";
                  position = "1920,0";
                  scale = 1.5;
                  status = "enable";
                }
              ];
            };
          }
          {
            profile = {
              name = "undocked";
              outputs = [
                {
                  criteria = "eDP-1";
                  status = "enable";
                }
              ];
            };
          }
        ];
    };

    # Direnv wrapper
    lorri.enable = true;

    udiskie = {
      enable = true;
      tray = "always";
    };
  };

  # Enable Sway
  wayland.windowManager.sway = sway-config;

  xdg.portal = {
    config = {
      common = {
        default = [ "gtk" ];
      };
      sway = {
        "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
      };
    };
    enable = true;
    extraPortals = with pkgs; [
      # gtk portal needed to make gtk apps happy
      xdg-desktop-portal-gtk
      xdg-desktop-portal-wlr
    ];
  };
}
