{ config, pkgs, ...}:
let 
	inherit (import ../../modules/vars.nix) keyboardLayout;
in
{
	imports = [
		./hardware.nix
		./filesystems.nix
		./limine.nix
		./desktop.nix
	];

	networking.hostName = "pepe";
	system.stateVersion = "26.11";

	# allow close source packages (nvidia drivers)
	nixpkgs.config.allowUnfree = true;

	# enable `nix flake` and `nixos-rebuild --flake` on the target machine.
	nix.settings.experimental-features = [ "nix-command" "flakes" ];
	nix.settings.auto-optimise-store = true;

	# automatic garbage collection to keep disk usage under control
	nix.gc = {
		automatic = true;
		dates = "weekly";
		options = "--delete-older-than 14d";
		persistent = true;
	};

	# home manager for pepe user
	home-manager = {
		useGlobalPkgs = true;
		useUserPackages = true;
		users.pepe = import ../../home/pepe;
	};

	# my user
	users.users.pepe = {
		isNormalUser = true;
		description = "Pepe";
		extraGroups = ["wheel" "networkmanager"];
		shell = pkgs.zsh;
	};

	#network
	networking.networkmanager.enable = true;
	
	# no swap partition: compressed in RAM
	zramSwap.enable = true;

	# keyboard, language, time
	console.keyMap = keyboardLayout;
	services.xserver.xkb.layout = keyboardLayout;
	i18n.defaultLocale = "en_US.UTF-8";
	time.timeZone = "Europe/Paris";

	# rtc in local time for windows alignement (dual boot)
	time.hardwareClockInLocalTime = true;
	
	programs.zsh.enable = true;
	environment.systemPackages = with pkgs; [
		git
		curl
		wget
		pciutils
		usbutils
		sbctl
	];
}

