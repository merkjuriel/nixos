{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";

    plasma-manager.url = "github:nix-community/plasma-manager";
    nixvim.url = "github:nix-community/nixvim";
    #niri.url = "github:sodiboo/niri-flake";

    windscribe.url = "github:parkerrdev/nixpkgs-windscribe";
  };

  outputs = 
    { self, nixpkgs, home-manager, ... }@inputs: 
    let
      hostname = "nixos";
      username = "me";
    in
    {
      nixosConfigurations."${hostname}" = nixpkgs.lib.nixosSystem {
        system = "x86-64-linux";
        specialArgs = inputs;

        modules = [ 
          # Import some config files
          ./modules/installed-pkgs.nix
          ./modules/configuration.nix 
          ./modules/hardware-configuration.nix

          # Import some modules
          inputs.nixvim.nixosModules.nixvim

          # Extra configuration
          {
            # -- GENERAL SETTINGS --

            system.stateVersion = "25.05"; # DO NOT CHANGE 

            # Bootloader.
            boot.loader.systemd-boot.enable = true;
            boot.loader.efi.canTouchEfiVariables = true;

            # Define your hostname
            networking.hostName = hostname; 

            # Define a user account. Don't forget to set a password with 'passwd'.
            users.users."${username}" = {
              isNormalUser = true;
              extraGroups = [ "networkmanager" "wheel" ];
            };


            # -- IMPORTS & OVERLAYS --

            imports = [
              home-manager.nixosModules.home-manager
            ];

            # Uncomment to use niri-flake
            #nixpkgs.overlays = [ inputs.niri.overlays.niri ];


            # -- HOME MANAGER --

            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              sharedModules = [
                inputs.plasma-manager.homeModules.plasma-manager
                # Uncomment to use niri-flake
                #inputs.niri.homeModules.niri
              ];

              # Basic home manager configuration
              users."${username}" = {
                imports = [ 
                  ./modules/home-manager/home.nix
                ];
                home.username = username;
                home.homeDirectory = "/home/${username}";
              };
            };
          }

        ];
      };
    };
}
