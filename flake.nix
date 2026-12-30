{
  description = "NixOS-Konfiguration robwei";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nixpkgs, disko, ... }:
    let
      mkHost = name: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit disko; };
        modules = [
          ./hosts/${name}
          ./modules/common.nix
          { networking.hostName = name; }
        ];
      };
    in {
      nixosConfigurations = nixpkgs.lib.genAttrs [
        "robcloud-fsn01"
      ] mkHost;
    };
}
