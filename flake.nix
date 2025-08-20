{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05";

    home-manager = {
      url = "github:nix-community/home-manager/release-25.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nixvim = {
      url = "github:nix-community/nixvim/nixos-25.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = 
    { self, nixpkgs, home-manager, plasma-manager, nixvim, ... }@inputs: 
    let
      username = "me";
    in
    {
      # Hostname is "nixos"
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86-64-linux";
        specialArgs = inputs;
        modules = [ 
          # Import some config files
          ./configuration.nix 
          ./hardware-configuration.nix

          # Import some modules
          nixvim.nixosModules.nixvim

          # You can add some system config here as well
          # as an attribute set { ... }
          {
            system.stateVersion = "25.05";
            imports = [
              home-manager.nixosModules.home-manager
            ];

            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.sharedModules = [
              plasma-manager.homeManagerModules.plasma-manager
            ];
            #home-manager.users."${username}" = import ./home.nix;
            home-manager.users."${username}" = { pkgs, ... }: {
              # The state version is required and should stay at the version you
              # originally installed.
              home.stateVersion = "25.05";

              imports = [ ./home.nix ];
            };
          }
        ];
      };
    };
}
