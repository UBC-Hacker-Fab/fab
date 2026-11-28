{
  description = "UBC Hackerfab Firmware Flake";

  inputs = {
    crane.url = "github:ipetkov/crane";
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    # For embedded targets
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ inputs.treefmt-nix.flakeModule ];
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem =
        {
          pkgs,
          lib,
          self',
          system,
          ...
        }:
        let
          # Pin tooling with rust-toolchain.toml
          toolchain = pkgs.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml;
          craneLib = (inputs.crane.mkLib pkgs).overrideToolchain (_: toolchain);

        in
        {
          # Include overlay
          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;
            overlays = [ inputs.rust-overlay.overlays.default ];
          };

          # Release packages
          packages = {
            gui = pkgs.callPackage ./nix/gui.nix { inherit craneLib; };

            default = self'.packages.gui;
          };

          checks = {
            inherit (self'.packages) gui; # Later add firmware and any other nix packages.
          };

          # Development packages go here
          devShells.default = pkgs.mkShell {
            packages = [
              pkgs.picotool
              pkgs.probe-rs-tools
              toolchain
            ];

            # Make sure libs necessary for the GUI are available.
            LD_LIBRARY_PATH = lib.makeLibraryPath self'.packages.gui.runtimeLibs;

            shellHook = ''
              export DEVSHELL_PREFIX="''${DEVSHELL_PREFIX}(fab dev) "
              export PS1="\[\033[32m\] ''${DEVSHELL_PREFIX}\033[0m ''${PS1}"
            '';
          };

          # This is so nix fmt and cargo fmt stay in sync
          treefmt = {
            programs.nixfmt.enable = true;
            programs.rustfmt = {
              enable = true;
              package = toolchain;
            };
          };
        };
    };
}
