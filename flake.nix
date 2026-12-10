{
  description = "rhwp.nix";

  nixConfig = {
    allow-import-from-derivation = false;
    extra-substituters = [ "https://cache.mulatta.io" ];
    extra-trusted-public-keys = [ "cache.mulatta.io-1:DrV+Oy2azNyVKM7ihhD1QoOetRUnW+1G6RWToUpSO4U=" ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay.inputs.nixpkgs.follows = "nixpkgs";
    rust-overlay.url = "github:oxalica/rust-overlay";
  };

  outputs =
    inputs@{
      nixpkgs,
      rust-overlay,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      eachSystem = lib.genAttrs systems;

      pkgsFor = eachSystem (
        system:
        import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          overlays = [ rust-overlay.overlays.default ];
        }
      );

      packageNames = builtins.attrNames (
        lib.filterAttrs (
          name: type: type == "directory" && builtins.pathExists (./packages + "/${name}/package.nix")
        ) (builtins.readDir ./packages)
      );

      mkPackagesFor =
        pkgs:
        let
          scope = lib.makeScope pkgs.newScope (
            self:
            {
              inherit inputs lib;
              flake = self;

              source = self.callPackage ./packages/source { };
              inherit (self.source) version cargoHash wasmBindgenVersion;
              rhwpSrc = self.source.src;
              wasm-bindgen-cli = self.callPackage ./packages/wasm-bindgen-cli { };
            }
            // lib.genAttrs packageNames (name: self.callPackage (./packages + "/${name}/package.nix") { })
          );
        in
        lib.filterAttrs (_name: lib.isDerivation) (lib.genAttrs packageNames (name: scope.${name}));

      packages = eachSystem (
        system:
        let
          packages = mkPackagesFor pkgsFor.${system};
        in
        packages // { default = packages.rhwp-cli; }
      );
    in
    {
      inherit packages;

      herculesCI = import ./effects.nix {
        pkgs = pkgsFor.x86_64-linux;
        devShell = inputs.self.devShells.x86_64-linux.default;
      };

      checks = eachSystem (
        system:
        lib.mapAttrs' (name: package: lib.nameValuePair "package-${name}" package) packages.${system}
        // {
          formatting = packages.${system}.formatter.check inputs.self;
        }
        // lib.optionalAttrs (system == "x86_64-linux") (
          # Oldest and newest supported releases, matching info.xml.
          lib.genAttrs [ "nextcloud33" "nextcloud35" ] (
            name:
            import ./tests/rhwp-nextcloud {
              inherit (inputs) self;
              pkgs = pkgsFor.${system};
              nextcloud = pkgsFor.${system}.${name};
            }
          )
        )
      );

      devShells = eachSystem (system: {
        default = import ./devshell.nix {
          pkgs = pkgsFor.${system};
          formatter = packages.${system}.formatter;
        };
      });

      nixosConfigurations.nextcloud-test = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit (inputs) self; };
        modules = [ ./tests/rhwp-nextcloud/vm.nix ];
      };

      formatter = eachSystem (system: packages.${system}.formatter);
    };
}
