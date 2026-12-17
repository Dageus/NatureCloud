{
  description = "CNV Development Environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config = {
            allowUnfree = true;
          };
        };
      in
      {
        devShells.default = pkgs.mkShell {
          nativeBuildInputs = with pkgs; [
            terraform
            tflint
            packer
            docker
            awscli2
            go
            jdk11
            maven
            jdt-language-server
          ];

          shellHook = ''
            echo "========== CNV Dev Environment Loaded =========="
            echo "== Infra"
            echo "terraform: $(terraform --version)"
            echo "packer: $(packer --version)"
            echo "aws: $(aws --version)"

            echo "== Dev"
            echo "java: $(java --version)"
            echo "maven: $(mvn --version)"

            echo "== Tooling"
            echo "go: $(go version)"
            echo "docker: $(docker --version)"
          '';
        };
      }
    );
}
