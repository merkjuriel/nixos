{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";

    plasma-manager.url = "github:nix-community/plasma-manager";
    nixvim.url = "github:nix-community/nixvim";
    catppuccin.url = "github:catppuccin/nix";

    windscribe.url = "github:parkerrdev/nixpkgs-windscribe";
    pano-scrobbler-flake.url = "github:kawaiiDango/pano-scrobbler-flake";
  };

  outputs = 
    { self, nixpkgs, home-manager, ... }@inputs: 
    let
      hostname = "nixos";
      username = "me";
      nixPath = "/etc/nixos";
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
          inputs.catppuccin.nixosModules.catppuccin
          inputs.nixvim.nixosModules.nixvim

          # Custom options
          # access with config.mine.foo
          {
            options = {
              mine.nixPath = nixpkgs.lib.mkOption { type = nixpkgs.lib.types.str; };
            };
            config = {
              mine.nixPath = nixPath;
            };
          }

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

            environment.systemPackages = [ inputs.pano-scrobbler-flake.packages.${"x86_64-linux"}.default ];


            # -- NIXOS-REBUILD --
            
            # Start gc when only min-free storage is left
            # And stop gc when max-free storage is available
            min-free = 10000000000; # 10 GB
            max-free = 25000000000; # 25 GB


            # -- HOME MANAGER --

            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              sharedModules = [
                inputs.plasma-manager.homeModules.plasma-manager
              ];

              # Basic home manager configuration
              users."${username}" = {
                imports = [ 
                  # Config files
                  ./modules/home-manager/home.nix
                  ./modules/home-manager/kde-plasma.nix
                  # Modules
                  inputs.catppuccin.homeModules.catppuccin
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
