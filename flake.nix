{
  description = "Personal developer notes attached to Git commits. Branch-scoped, rebase-safe, local-first";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    git-hooks-nix = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:cachix/git-hooks.nix";
    };
  };

  outputs = inputs @ {
    self,
    flake-parts,
    ...
  }:
    flake-parts.lib.mkFlake {inherit inputs;} {
      imports = [inputs.git-hooks-nix.flakeModule];
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      perSystem = {
        config,
        # self',
        # inputs',
        pkgs,
        ...
      }: {
        pre-commit.settings.package = pkgs.prek;
        pre-commit.settings.hooks = {
          # Non-language specific hooks
          trim-trailing-whitespace.enable = true;
          tagref.enable = true;
          end-of-file-fixer.enable = true;
          check-added-large-files.enable = true;
          check-shebang-scripts-are-executable.enable = true;
          typos.enable = true;
          lychee.enable = true;
          check-merge-conflicts.enable = true;

          # Nix hooks
          alejandra.enable = true;
          deadnix.enable = true;
          statix.enable = true;
          nil.enable = true;

          # Markdown hooks
          rumdl.enable = true;

          # Go hooks
          gofmt.enable = true;
          gotest.enable = true;
          revive.enable = true;
          staticcheck.enable = true;
          golangci-lint.enable = true;
        };

        devShells.default = pkgs.mkShell {
          inherit (config.pre-commit) shellHook;
          buildInputs = config.pre-commit.settings.enabledPackages;
          inputsFrom = [config.packages.default];
        };

        packages.default = pkgs.callPackage ./nix/package.nix {};

        apps.default = {
          type = "app";
          program = pkgs.lib.getExe config.packages.default;
          meta = {inherit (config.packages.default.meta) description;};
        };
      };
      flake = {
        overlays.default = final: _prev: {
          git-remarks = self.packages.${final.stdenv.hostPlatform.system}.default;
        };
      };
    };
}
