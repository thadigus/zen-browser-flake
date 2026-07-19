{
  description = "A stable Nix Flake for Zen Browser";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
  };

  outputs = { nixpkgs, ... }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});
    in {
      packages = forAllSystems (pkgs: rec {
        zen-browser = pkgs.callPackage ./default.nix { };
        default = zen-browser;
      });
      overlays.default = final: _prev: { zen-browser = final.callPackage ./default.nix { }; };
    };
}
