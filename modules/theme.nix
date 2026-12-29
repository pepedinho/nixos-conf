let
	palette = {
		rosewater = "#f4dbd6";
		flamingo = "#f0c6c6";
		pink = "#f5bde6";
		mauve = "#c6a0f6";
		red = "#ed8796";
		maroon = "#ee99a0";
		peach = "#f5a97f";
		yellow = "#eed49f";
		green = "#a6da95";
		teal = "#8bd5ca";
		sky = "#91d7e3";
		sapphire = "#7dc4e4";
		blue = "#8aadf4";
		lavender = "#b7bdf8";
		text = "#cad3f5";
		subtext1 = "#b8c0e0";
		subtext0 = "#a5adcb";
		overlay2 = "#939ab7";
		overlay1 = "#8087a2";
		overlay0 = "#6e738d";
		surface2 = "#5b6078";
		surface1 = "#494d64";
		surface0 = "#363a4f";
		base = "#24273a";
		mantle = "#1e2030";
		crust = "#181926";
	};

	hexDigits = {
		"0" = 0; "1" = 1; "2" = 2; "3" = 3; "4" = 4;
		"5" = 5; "6" = 6; "7" = 7; "8" = 8; "9" = 9;
		"a" = 10; "b" = 11; "c" = 12; "d" = 13; "e" = 14; "f" = 15;
	};

	hexValue = c: hexDigits.${c};

	# "#c6a0f6" -> "rgb(198, 160, 246)"
	rgb = color:
		let
			hex = builtins.substring 1 6 color;
			byte = i: hexValue (builtins.substring i 1 hex) * 16
				+ hexValue (builtins.substring (i + 1) 1 hex);
		in
		"rgb(${toString (byte 0)}, ${toString (byte 2)}, ${toString (byte 4)})";
in
{
	inherit palette rgb;

	accent = palette.mauve;
	font = "JetBrainsMono Nerd Font";
	fontSize = 10;
	uiFontSize = 12;

	radius = 10;
	borderSize = 2;
	gaps = {
		inner = 5;
		outer = 12;
	};

	opacity = {
		active = 1.0;
		inactive = 1.0;
	};
}
