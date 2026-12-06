{
  description = "My personal NUR repository";

  # Hits for packages pulled from github:numtide/llm-agents.nix
  nixConfig = {
    extra-substituters = ["https://cache.numtide.com"];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    devenv-root = {
      url = "file+file:///dev/null";
      flake = false;
    };
    devenv = {
      url = "github:cachix/devenv";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    # Formerly nix-ai-tools. Provides grok, codex, chatgpt, copilot-cli, claude-code, …
    # Intentionally does NOT follow nixpkgs so binary cache.numtide.com hits.
    llm-agents.url = "github:numtide/llm-agents.nix";
    flake-parts.url = "github:hercules-ci/flake-parts";
    # Stable side of the split pin: the OS outputs (nixosConfigurations,
    # checks, ISO) build against this, while user packages stay on
    # nixpkgs-unstable (see flake-parts.nix).
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    systems.url = "github:nix-systems/default";
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };
  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;} {
      systems = import inputs.systems;

      imports = [
        inputs.devenv.flakeModule
        inputs.treefmt-nix.flakeModule
        ./flake-parts.nix
      ];
    };
}
