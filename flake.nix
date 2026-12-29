{
	description = "My personal NixOS config";

	# project dependencys
	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

		home-manager = {
			url = "github:nix-community/home-manager/release-26.11";
			inputs.nixpkgs.follows = "nixpkgs";
		};
	};

	outputs = { self, nixpkgs, home-manager, ...}: {
		nixosConfigurations.pepe = nixpkgs.lib.nixosSystem {
			system = "x86_64-linux";
			modules = [
				./hosts/pepe/default.nix
				home-manager.nixosModules.home-manager
			];
		};
	};
}
