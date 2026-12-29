{ ... }:

let
	theme = import ../../modules/theme.nix;
	inherit (theme) palette font uiFontSize borderSize radius accent;
in
{
	services.mako = {
		enable = true;
		package = null;

		settings = {
			layer = "overlay";
			anchor = "top-right";
			margin = 12;
			padding = 10;
			width = 340;
			height = 140;
			border-size = borderSize;
			border-radius = radius;
			border-color = accent;
			background-color = palette.base;
			text-color = palette.text;
			progress-color = "over ${palette.surface1}";
			font = "${font} ${toString uiFontSize}";
			icons = true;
			max-icon-size = 48;
			default-timeout = 5000;
			ignore-timeout = false;
			markup = true;
			actions = true;
			format = "<b>%s</b>\\n%b";

			"urgency=low" = {
				border-color = palette.blue;
			};
			"urgency=normal" = {
				border-color = accent;
			};
			"urgency=critical" = {
				border-color = palette.red;
			};
		};
	};
}
