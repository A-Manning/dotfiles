{
  config,
  git-checkout-remote,
  git-hook-deny-fixme,
  pkgs,
  ...
}:

{
  imports = [
    ./opencode.nix
    ./vscodium.nix
    ./waybar
  ];

  programs = {
    direnv = {
      enable = true;
      enableZshIntegration = true;
    };

    firefox = {
      # required because `home.stateVersion` is less than "26.05", which is
      # when "${config.xdg.configHome}/mozilla/firefox" became the default
      configPath = "${config.xdg.configHome}/mozilla/firefox";
      enable = true;
      # Compiling from source takes a very long time
      package = pkgs.firefox-bin;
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

    man = {
      # The executable is installed system-wide.
      package = null;
    };

    micro = {
      enable = true;
      # The executable is installed system-wide.
      package = null;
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
      # The executable and completions are installed system-wide.
      package = null;
      history = {
        saveNoDups = true;
        size = 100000;
      };
      initContent = ''
        setopt hist_ignore_space
        # Set shell options
        set_opts=(
          hist_ignore_dups hist_ignore_space hist_save_no_dups
          share_history no_append_history no_extended_history no_hist_expire_dups_first
          no_hist_find_no_dups no_hist_ignore_all_dups
        )
        for opt in "''${set_opts[@]}"; do
          setopt "$opt"
        done
        unset opt set_opts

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
}
