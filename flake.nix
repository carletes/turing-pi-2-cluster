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
            cfssl
            go-jsonnet
            gojsontoyaml
            jsonnet-bundler
            jsonnet-language-server
            kubectl
            kubernetes-helm
            kustomize
            minicom
            openssl
            python3
            rkdeveloptool

            # Keep this line if you use bash.
            bashInteractive
          ];

          shellHook = ''
            export KUBECONFIG=~/.kube/turingpi.yaml
          '';
        };

        packages =
          let
            buildFio = (arch:
              let
                pkgs = import nixpkgs { inherit system; crossSystem = arch; };
              in
              pkgs.dockerTools.buildLayeredImage {
                name = "docker.io/carletes/fio-${arch}";

                contents = [
                  pkgs.bash
                  pkgs.coreutils
                  pkgs.fio
                ];

                config = {
                  Cmd = [
                    "${pkgs.bash}/bin/bash"
                  ];
                  WorkingDir = "/";
                };
              }
            );
          in
          {
            fio-image = buildFio "aarch64-linux";
            fio-image-native = buildFio system;
          };
      }
    );
}
