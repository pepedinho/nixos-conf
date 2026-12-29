{ lib, ... }:

let
	theme = import ../../modules/theme.nix;
	inherit (theme) palette font fontSize;
	
	hex = color: lib.removePrefix "#" color;
in
{
	programs.ghostty = {
		enable = true;
		package = null;
		systemd.enable = false;

		settings = {
			theme = "catppuccin-macchiato";
			font-family = font;
			font-size = fontSize;
			window-step-resize = true;
			shell-integration-features = "no-cursor";
			cursor-style = "block";
			cursor-style-blink = true;
		};

		themes.catppuccin-macchiato = {
			background = hex palette.base;
			foreground = hex palette.text;
			cursor-color = hex palette.rosewater;
			selection-background = hex palette.surface2;
			selection-foreground = hex palette.text;
			palette = [
				"0=${palette.surface1}"
				"1=${palette.red}"
				"2=${palette.green}"
				"3=${palette.yellow}"
				"4=${palette.blue}"
				"5=${palette.pink}"
				"6=${palette.teal}"
				"7=${palette.text}"
				"8=${palette.surface2}"
				"9=${palette.red}"
				"10=${palette.green}"
				"11=${palette.yellow}"
				"12=${palette.blue}"
				"13=${palette.pink}"
				"14=${palette.teal}"
				"15=${palette.subtext1}"
			];
		};
	};
}

