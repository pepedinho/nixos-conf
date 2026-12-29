{ config, pkgs, ...}:

{
	imports = [
		./hardware.nix
		./filesystems.nix
		./limine.nix
	];

	networking.hostName = "pepe";
	system.stateVersion = "26.11";

	# allow close source packages (nvidia drivers)
	nixpkgs.config.allowUnfree = true;

	# enable `nix flake` and `nixos-rebuild --flake` on the target machine.
	nix.settings.experimental-features = [ "nix-command" "flakes" ];
}

