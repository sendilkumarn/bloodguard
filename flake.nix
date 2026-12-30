{
  description = "bloodguard — catches common dangerous actions by coding agents before they run";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachSystem [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
      "x86_64-darwin"
    ] (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        version = "0.1.0";
        targets = {
          x86_64-linux = {
            triple = "x86_64-unknown-linux-gnu";
            sha256 = "0000000000000000000000000000000000000000000000000000";
          };
          aarch64-linux = {
            triple = "aarch64-unknown-linux-gnu";
            sha256 = "0000000000000000000000000000000000000000000000000000";
          };
          aarch64-darwin = {
            triple = "aarch64-apple-darwin";
            sha256 = "0000000000000000000000000000000000000000000000000000";
          };
          x86_64-darwin = {
            triple = "x86_64-apple-darwin";
            sha256 = "0000000000000000000000000000000000000000000000000000";
          };
        };
        target = targets.${system};
      in {
        packages.default = pkgs.stdenv.mkDerivation {
          pname = "bloodguard";
          inherit version;

          src = pkgs.fetchurl {
            url = "https://github.com/sendilkumarn/bloodguard/releases/download/v${version}/bloodguard-v${version}-${target.triple}.tar.gz";
            sha256 = target.sha256;
          };

          nativeBuildInputs = pkgs.lib.optionals pkgs.stdenv.isLinux [ pkgs.autoPatchelfHook ];
          sourceRoot = ".";

          installPhase = ''
            runHook preInstall
            install -Dm755 bloodguard $out/bin/bloodguard
            runHook postInstall
          '';

          meta = with pkgs.lib; {
            description = "Catches common dangerous actions by coding agents before they run";
            homepage = "https://github.com/sendilkumarn/bloodguard";
            license = licenses.asl20;
            mainProgram = "bloodguard";
            platforms = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin" ];
          };
        };

        apps.default = flake-utils.lib.mkApp {
          drv = self.packages.${system}.default;
        };

        devShells.default = pkgs.mkShell {
          packages = with pkgs; [
            clang
            curl
            git
          ];
        };
      });
}
