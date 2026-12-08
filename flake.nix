{
  description = "Scully's NixOS configuration";

  inputs = {
    nixpkgs.url = 
      "github:NixOS/nixpkgs/nixos-unstable";

    codex-nixpkgs.url = "github:NixOS/nixpkgs/f4a03c008967841f2a0b3cb7c436fc6fc31671f6";

    nixarchy = {
      url = "github:olafkfreund/nixarchy/release";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, nixarchy, codex-nixpkgs, ...}: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";

      modules = [
        ./configuration.nix

        nixarchy.nixosModules.nixarchy
        nixarchy.inputs.home-manager.nixosModules.home-manager
        ./nixarchy-apps.nix

        {
	  environment.systemPackages = [
	    nixarchy.inputs.hyprland.inputs.hyprland-guiutils.packages.x86_64-linux.default
	  ];

          nixpkgs.overlays = [
            (final: prev: {
              codex = codex-nixpkgs.legacyPackages.${prev.stdenv.hostPlatform.system}.codex.overrideAttrs (old: {
                # Upstream fix: NixOS/nixpkgs#584667.
                buildInputs = old.buildInputs ++ (with codex-nixpkgs.legacyPackages.${prev.stdenv.hostPlatform.system}; [
                  aws-lc oniguruma sqlite zstd
                ]);
              });
            })
          ];

          programs.nixarchy = {
            enable = true;
            user = "scully";
            flake = "/home/scully/nixos-config";
          };

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;

            users.scully = {
              imports = [
                nixarchy.homeManagerModules.nixarchy
              ];

            programs.nixarchy.enable = true;

            # Nixarchy's currently tested Home Manager baseline.
            home.stateVersion = "25.05";
          };
         };
        }
      ];
    };
  };
}
