{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs"; # use the same nixpkgs, no second copy
    };
    dwm-src = {
      url = "github:<put github user here>/dwm";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    dwm-src,
    ...
  }: let
    # Every host = its own hosts/<name>/ + the shared modules + home-manager.
    mkHost = name:
      nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {inherit dwm-src;};
        modules = [
          ./hosts/${name}
          ./configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users."<put username here>" = import ./home.nix;
          }
        ];
      };
  in {
    # `sudo nixos-rebuild switch --flake ~/nixos` picks the entry matching the hostname.
    nixosConfigurations = {
      "<put hostname here>" = mkHost "host1";
      # The attribute name must match networking.hostName in hosts/<dir>/default.nix
      "<put second hostname here>" = mkHost "host2";
    };
  };
}
