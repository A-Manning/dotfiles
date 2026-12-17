{ pkgs, pkgs-unstable, ... }:

{
  programs.opencode = {
    cli = {
      attention = {
        notifications = true;
        sound = true;
        sounds = {
          permission = "${./you-suffer.mp3}";
        };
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
    context = ''
      # Command-line tools

      When you need a command-line tool, first check whether a suitable
      integration or MCP tool is already available. Otherwise, check for the
      executable with `command -v <tool>`. If it is unavailable, use
      `nix-shell -p <package> --run '<command>'` to run it in a temporary
      environment instead of installing it permanently. For example, use
      `nix-shell -p gh --run 'gh pr view ...'` to run GitHub CLI.

      # Editing

      Discuss changes with me before making any changes yourself.

      # Searching

      For file-content searches, use the built-in `grep` tool or ripgrep
      (`rg`) with its default ignore handling. Do not invoke GNU `grep`,
      `egrep`, or `fgrep`. Respect `.gitignore` and `.git/info/exclude`;
      do not disable ignore rules unless explicitly requested.

      # Testing

      Be conservative when adding unit tests.
      Do not run integration tests yourself, I will run them on a VPS and share
      the output.
    '';
    enable = true;
    mutableSettings = true;
    package = pkgs-unstable.opencode;
    settings = {
      permissions = [
        {
          action = "*";
          effect = "ask";
          resource = "*";
        }
        {
          action = "edit";
          effect = "deny";
          resource = "local/**";
        }
        {
          action = "edit";
          effect = "deny";
          resource = "**/local/**";
        }
        {
          action = "external_directory";
          effect = "ask";
          resource = "*";
        }
        {
          action = "read";
          effect = "allow";
          resource = "*";
        }
        {
          action = "read";
          effect = "deny";
          resource = "local/**";
        }
        {
          action = "read";
          effect = "deny";
          resource = "**/local/**";
        }
        {
          action = "shell";
          effect = "ask";
          resource = "*";
        }
        {
          action = "shell";
          effect = "deny";
          resource = "grep *";
        }
        {
          action = "shell";
          effect = "deny";
          resource = "egrep *";
        }
        {
          action = "shell";
          effect = "deny";
          resource = "fgrep *";
        }
      ];
      plugins = [
        "${pkgs.opencode-claude-auth}/lib/node_modules/opencode-claude-auth"
      ];
      providers = {
        openrouter = {
          models = {
            "google/gemini-4-neon" = {
              settings = {
                provider = {
                  only = [ "google-vertex/global" ];
                  allow_fallbacks = false;
                };
              };
            };
            "moonshotai/kimi-k3" = {
              settings = {
                provider = {
                  only = [ "wafer/us" ];
                  allow_fallbacks = false;
                };
              };
            };
            "moonshotai/kimi-k3.1-pro" = {
              settings = {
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
              settings = {
                provider = {
                  only = [ "deepinfra/fp8" ];
                  allow_fallbacks = false;
                };
              };
            };
            "xiaomi/mimo-v2.6-pro" = {
              settings = {
                provider = {
                  only = [ "deepinfra/fp8" ];
                  allow_fallbacks = false;
                };
              };
            };
            "z-ai/glm-5.3" = {
              settings = {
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
              settings = {
                order = [ "token-pass" ];
              };
            };
          };
        };
      };
      update = "disable";
    };
    validateFiles = {
      cli = true;
      config = true;
    };
  };
}
