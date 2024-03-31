{
  description = "Turing Pi 2 cluster setup";

  inputs.nixpkgs.url = "nixpkgs/nixos-unstable";
  inputs.flake-utils.url = "github:numtide/flake-utils";

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            ansible
            kubectl
            kubernetes-helm
            minicom
            openssl
            python3
            rkdeveloptool

            # Keep this line if you use bash.
            bashInteractive
          ];

          shellHook = ''
          '';
        };
      });
}
