{
  description = "Blocksense Dev Shells";

  nixConfig = {
    extra-substituters = [
      "https://cache.metacraft-labs.com/blocksense-public"
      "https://cache.metacraft-labs.com/metacraft-public"
    ];
    extra-trusted-public-keys = [
      "blocksense-public:OOgTc0ye1FONCiVHMrbpScc/HP+lX3uoU0EfwzX6ypE="
      "metacraft-public:UtS6PK+p0uZaJK3i/jD2DQOjTpddhQUQmNQDQih5N4Q="
    ];
  };

  inputs = {
    nixos-modules.url = "github:metacraft-labs/nixos-modules";
    nixpkgs.follows = "nixos-modules/nixpkgs";
    flake-parts.follows = "nixos-modules/flake-parts";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];

      perSystem =
        {
          lib,
          pkgs,
          inputs',
          ...
        }:
        let
          mcl-pkgs = inputs'.mcl-blockchain.legacyPackages;
          commonPkgs =
            with pkgs;
            [
              pkg-config
              curl
              libusb1
              openssl
              zstd
            ]
            ++ lib.optionals pkgs.stdenv.isLinux [
              udev
            ]
            ++ lib.optionals stdenv.isDarwin [
              iconv
            ];

          rustPkgs = commonPkgs ++ [
            mcl-pkgs.rust-latest
          ];

          nodejsPkgs =
            let
              nodejs = pkgs.nodejs_24;
              corepack = pkgs.corepack.override { inherit nodejs; };
            in
            commonPkgs
            ++ [
              nodejs
              corepack
              pkgs.python3
            ];

          mkShell = pkgSet: pkgs.mkShell { packages = pkgSet; };
        in
        {
          devShells = {
            default = mkShell (rustPkgs ++ nodejsPkgs);
            rust = mkShell rustPkgs;
            nodejs = mkShell nodejsPkgs;
          };
        };
    };
}
