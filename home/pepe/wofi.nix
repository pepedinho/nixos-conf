{ ... }:

let
	theme = import ../../modules/theme.nix;
	inherit (theme) palette font radius borderSize;
in
{
	programs.wofi = {
		enable = true;
		package = null;

		settings = {
			show = "drun";
			width = 420;
			height = 480;
			location = "top";
			yoffset = 64;
			xoffset = 0;
			prompt = "Launch";
			allow_images = true;
			image_size = 28;
			insensitive = true;
			matching = "fuzzy";
			gtk_dark = true;
			hide_scroll = true;
		};

		style = ''
			@define-color base ${palette.base};
			@define-color crust ${palette.crust};
			@define-color surface0 ${palette.surface0};
			@define-color surface1 ${palette.surface1};
			@define-color text ${palette.text};
			@define-color overlay1 ${palette.overlay1};
			@define-color mauve ${palette.mauve};

			* {
				font-family: "${font}", monospace;
				font-size: 13px;
			}

			window {
				background-color: alpha(@base, 0.96);
				border: ${toString borderSize}px solid @mauve;
				border-radius: ${toString radius}px;
			}

			#outer-box {
				padding: 8px;
			}

			#input {
				background-color: @surface0;
				color: @text;
				border: 1px solid @surface1;
				border-radius: 8px;
				padding: 8px 10px;
				margin-bottom: 8px;
			}

			#input:focus {
				border-color: @mauve;
			}

			#scroll,
			#inner-box {
				background: transparent;
			}

			#entry {
				padding: 8px 10px;
				border-radius: 8px;
				background: transparent;
			}

			#entry:selected {
				background-color: @mauve;
			}

			#entry:selected #text {
				color: @crust;
			}

			#text {
				color: @text;
				margin-left: 6px;
			}

			#img {
				margin-right: 6px;
			}

			#prompt {
				color: @overlay1;
			}
		'';
	};
}
