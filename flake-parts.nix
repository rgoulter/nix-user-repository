{inputs, ...}: {
  imports = [
    ./flake-parts/devenv.nix
    ./flake-parts/nixos.nix
    ./flake-parts/treefmt.nix
    ./pkgs/flake-part.nix
  ];

  # flake-parts takes perSystem pkgs from the `nixpkgs` input by default;
  # this flake names it `nixpkgs-unstable`, so point pkgs at it explicitly.
  perSystem = {system, ...}: {
    _module.args.pkgs = inputs.nixpkgs-unstable.legacyPackages.${system};
  };
}
