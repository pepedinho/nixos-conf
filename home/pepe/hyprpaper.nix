{ ... }:

{
	services.hyprpaper = {
		enable = true;

		settings = {
			splash = false;
			ipc = true;

			wallpaper = [
				{
					monitor = "";
					path = "${./assets/wallpapers/neon-genesis.jpg}";
					fit_mode = "cover";
				}
			];
		};
	};
}
