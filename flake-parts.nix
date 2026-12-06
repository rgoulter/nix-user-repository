{inputs, ...}: {
  imports = [
    ./flake-parts/devenv.nix
    ./flake-parts/nixos.nix
    ./flake-parts/treefmt.nix
    ./pkgs/flake-part.nix
  ];

  # perSystem pkgs stays on unstable: user packages track nixpkgs-unstable,
  # while the OS side (nixosConfigurations, checks, ISO) takes the stable
  # `nixpkgs` input. flake-parts would default pkgs to `nixpkgs`, so point
  # it at unstable explicitly.
  perSystem = {system, ...}: {
    _module.args.pkgs = inputs.nixpkgs-unstable.legacyPackages.${system};
  };
}
