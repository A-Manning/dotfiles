{
  pkgs,
  system,
  vscode-extensions,
  ...
}:

{
  programs.vscodium = {
    enable = true;
    mutableExtensionsDir = false;
    profiles.default = {
      extensions =
        let
          inherit (vscode-extensions.extensions.${system}) open-vsx vscode-marketplace;
          rust-analyzer = open-vsx.rust-lang.rust-analyzer.override (old: {
            mktplcRef = old.mktplcRef // { version = "0.4.3114"; };
            vsix = pkgs.fetchurl {
              url = "https://open-vsx.org/api/rust-lang/rust-analyzer/linux-x64/0.4.3114/file/rust-lang.rust-analyzer-0.4.3114@linux-x64.vsix";
              sha256 = "91c6a3129e2ca58fcdae815fe1a285af331befbf353ef0fd111d1f6fa13af3d1";
            };
          });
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
          rust-analyzer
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
}
