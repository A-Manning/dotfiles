{
  inputs = {
    git-checkout-remote = {
      flake = false;
      url = "path:../scripts/git/git-checkout-remote.sh";
    };
    git-hook-deny-fixme = {
      flake = false;
      url = "path:../.config/git/hooks/deny-fixme.sh";
    };
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    kmonad.url = "github:kmonad/kmonad?dir=nix";
    kmonad-config = {
      flake = false;
      url = "path:../.config/kmonad/config.kbd";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/release-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    vscode-extensions.url = "github:nix-community/nix-vscode-extensions";
  };
  outputs =
    {
      git-checkout-remote,
      git-hook-deny-fixme,
      home-manager,
      kmonad,
      kmonad-config,
      nixpkgs,
      nixpkgs-unstable,
      vscode-extensions,
      ...
    }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations."ash-thinkpad-p16v" = nixpkgs.lib.nixosSystem {
        inherit system;

        modules = [ ./hosts/ash-thinkpad-p16v ];

        specialArgs = {
          inherit
            git-checkout-remote
            git-hook-deny-fixme
            home-manager
            kmonad
            kmonad-config
            system
            vscode-extensions
            ;
          pkgs-unstable = nixpkgs-unstable.legacyPackages.${system};
        };
      };
    };
}
