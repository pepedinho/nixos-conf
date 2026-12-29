{ config, pkgs, ...}:

{
	boot.loader.efi.canTouchEfiVariables = true;
	boot.loader.efi.efiSysMountPoint = "/boot";

	boot.loader.timeout = 5;

	boot.loader.limine = {
		enable = true;
		efiSupport = true;

		secureBoot = {
			enable = true;
			autoGenerateKeys = true;
			autoEnrollKeys.enable = true;
		};

		maxGenerations = 5;

		extraEntries = ''
		  /Windows
			  protocol: efi
			  path: guid(4e22710c-bf65-4b0f-a4f3-4cb2e18df5c8):/EFI/Microsoft/Boot/bootmgfw.efi
		'';
	};
}
