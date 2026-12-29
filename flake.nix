{
	description = "My personal NixOS config";

	# project dependencys
	inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
	};

	outputs = { self, nixpkgs, ...}: {
		nixosConfigurations.pepe = nixpkgs.lib.nixosSystem {
			system = "x86_64-linux";
			modules = [
				./hosts/pepe/default.nix
			];
		};
	};
}
