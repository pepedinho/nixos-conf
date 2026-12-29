{ ... }:

let
	theme = import ../../modules/theme.nix;
	inherit (theme) palette font radius borderSize rgb;

	base = rgb palette.base;
	mauve = rgb palette.mauve;
	text = rgb palette.text;
	green = rgb palette.green;
	red = rgb palette.red;
	yellow = rgb palette.yellow;
	overlay1 = rgb palette.overlay1;
in
{
	programs.hyprlock = {
		enable = true;
		# Hyprlock est déjà installé côté système
		package = null;

		settings = {
			general = {
				hide_cursor = true;
				ignore_empty_input = true;
			};

			background = [
				{
					monitor = "";
					path = "screenshot";
					color = base;
					blur_passes = 3;
					blur_size = 8;
					noise = 0.02;
					contrast = 0.9;
					brightness = 0.7;
					vibrancy = 0.2;
				}
			];

			input-field = [
				{
					monitor = "";
					size = "320, 52";
					position = "0, 0";
					halign = "center";
					valign = "center";
					outline_thickness = borderSize;
					rounding = radius;
					dots_center = true;
					dots_size = 0.25;
					dots_spacing = 0.3;
					fade_on_empty = false;
					hide_input = false;
					outer_color = mauve;
					inner_color = base;
					font_color = text;
					check_color = green;
					fail_color = red;
					capslock_color = yellow;
					placeholder_text = ''<span foreground="${palette.overlay1}">Enter password</span>'';
					fail_text = "<i>$FAIL <b>($ATTEMPTS)</b></i>";
					shadow_passes = 2;
					shadow_size = 4;
					shadow_color = "rgba(0, 0, 0, 0.35)";
				}
			];

			label = [
				{
					monitor = "";
					text = "󰌾  pepe@pepe";
					font_family = font;
					font_size = 28;
					color = text;
					position = "0, 110";
					halign = "center";
					valign = "center";
				}
				{
					monitor = "";
					text = "Welcome back";
					font_family = font;
					font_size = 14;
					color = overlay1;
					position = "0, 62";
					halign = "center";
					valign = "center";
				}
			];
		};
	};
}
