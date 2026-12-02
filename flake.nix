{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    treefmt-nix.url = "github:numtide/treefmt-nix";
  };
  outputs = {
    flake-utils,
    nixpkgs,
    treefmt-nix,
    self,
    ...
  }:
    flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = import nixpkgs {inherit system;};

        treefmtConfig = {...}: {
          projectRootFile = "flake.nix";
          programs = {
            alejandra.enable = true;
            prettier.enable = true;
          };
        };

        treefmtEval = treefmt-nix.lib.evalModule pkgs (treefmtConfig {inherit pkgs;});
      in {
        formatter = treefmtEval.config.build.wrapper;

        packages = {
          default = pkgs.stdenv.mkDerivation rec {
            pname = "cpatino.com";
            version = "0.1.0";
            src = ./.;

            pnpmDeps = pkgs.fetchPnpmDeps {
              inherit pname version src;
              fetcherVersion = 5;
              hash = "sha256-5HaP4VVCREsUh+RC9v91J1e+lV+ZIEMQVuwWVFnL1AA=";
            };

            buildInputs = with pkgs; [
              nodejs
              pnpm
              pnpmConfigHook
            ];

            installPhase = ''
              pnpm run build

              mkdir -p $out
              cp -r dist/* $out/
            '';
          };
        };
      }
    );
}
