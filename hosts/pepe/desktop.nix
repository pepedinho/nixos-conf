{ config, pkgs, ... }:

{
	programs.hyprland = {
		enable = true;
		withUWSM = true;
		xwayland.enable =  true;
	};

	# login screen (greetd)
	services.greetd = {
		enable = true;
		useTextGreeter = true;
		settings.default_session = {
			user = "greeter";
			command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions --default-session hyprland-uwsm";
		};
	};

	# audio (PipeWire)
	services.pipewire = {
		enable = true;
		alsa.enable = true;
		pulse.enable = true;
	};

	# desktop integration
	programs.dconf.enable = true;
	services.gvfs.enable = true;
	services.udisks2.enable = true;
	security.pam.services.hyprlock = {};

	fonts.packages = with pkgs; [
		nerd-fonts.jetbrains-mono
	];

	# desktop tools
	environment.systemPackages = with pkgs; [
		waybar
		wofi
		mako
		ghostty
		nautilus
		brave
		discord
		hyprpaper
		hyprlock
		hypridle
		hyprpolkitagent
		hyprpicker
		grim
		slurp
		swappy
		wl-clipboard
		cliphist
		brightnessctl
		playerctl
		pavucontrol
		networkmanagerapplet
	];
}
