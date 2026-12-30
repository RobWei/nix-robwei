{
  description = "NixOS-Konfiguration robwei";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";
  };
  outputs = { nixpkgs, disko, sops-nix, ... }:
    let
      mkHost = name: nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
	specialArgs = { inherit disko sops-nix; };
        modules = [
          ./hosts/${name}
          ./modules/common.nix
          { networking.hostName = name; }
        ];
      };
    in {
      nixosConfigurations = nixpkgs.lib.genAttrs [
        "robcloud-fsn01"
	"robcloud-bgp01"
      ] mkHost;
    };
}
