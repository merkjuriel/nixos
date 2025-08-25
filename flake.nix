{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-25.05";
    home-manager.url = "github:nix-community/home-manager/release-25.05";

    plasma-manager.url = "github:nix-community/plasma-manager";
    nixvim.url = "github:nix-community/nixvim/nixos-25.05";
    niri.url = "github:sodiboo/niri-flake";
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
          ./modules/configuration.nix 
          ./modules/hardware-configuration.nix

          # Import some modules
          inputs.nixvim.nixosModules.nixvim

          # Extra configuration
          {
            # -- GENERAL SETTINGS --

            # This value determines the NixOS release from which the default
            # settings for stateful data, like file locations and database versions
            # on your system were taken. It‘s perfectly fine and recommended to leave
            # this value at the release version of the first install of this system.
            # Before changing this value read the documentation for this option
            # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
            system.stateVersion = "25.05"; # Did you read the comment?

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

            nixpkgs.overlays = [ 
              inputs.niri.overlays.niri 
            ];

            # -- HOME MANAGER --

            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              sharedModules = [
                inputs.plasma-manager.homeManagerModules.plasma-manager
                inputs.niri.homeModules.niri
              ];

              # Basic home manager configuration
              users."${username}" = {
                imports = [ ./modules/home.nix ];
                home.username = username;
                home.homeDirectory = "/home/${username}";
              };
            };
          }

        ];
      };
    };
}
