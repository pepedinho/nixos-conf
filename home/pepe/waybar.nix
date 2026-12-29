{ pkgs, lib, ... }:

let
	theme = import ../../modules/theme.nix;
	inherit (theme) palette font uiFontSize radius;

	powerMenu = pkgs.writeShellScript "waybar-power-menu" ''
		export PATH="${lib.makeBinPath (with pkgs; [ wofi hyprlock hyprland systemd ])}:$PATH"
		choice=$(printf '%s\n' "Lock" "Logout" "Suspend" "Reboot" "Power off" \
			| wofi --dmenu --prompt "Power" --width 220 --lines 5)
		case "$choice" in
			Lock) hyprlock ;;
			Logout) hyprctl dispatch exit ;;
			Suspend) systemctl suspend ;;
			Reboot) systemctl reboot ;;
			"Power off") systemctl poweroff ;;
		esac
	'';
in
{
	programs.waybar = {
		enable = true;

		settings = [{
			layer = "top";
			position = "top";
			height = 34;
			spacing = 4;
			"margin-top" = 6;
			"margin-left" = 8;
			"margin-right" = 8;
			"reload_style_on_change" = true;

			"modules-left" = [ "hyprland/workspaces" "hyprland/window" "mpris" ];
			"modules-center" = [ "clock" ];
			"modules-right" = [ "cpu" "memory" "network" "pulseaudio" "custom/power" ];

			"hyprland/workspaces" = {
				format = "{name}";
				"on-scroll-up" = "hyprctl dispatch workspace e+1";
				"on-scroll-down" = "hyprctl dispatch workspace e-1";
				"sort-by" = "number";
			};

			"hyprland/window" = {
				format = "{title}";
				"max-length" = 50;
				"separate-outputs" = false;
			};

			mpris = {
				format = "󰎆 {dynamic}";
				"max-length" = 30;
				"tooltip-format" = "{player} — {title} ({album})";
				"on-click" = "playerctl play-pause";
				"on-scroll-up" = "playerctl next";
				"on-scroll-down" = "playerctl previous";
				"player-icons" = {
					default = "󰎆";
					spotify = "󰓇";
					firefox = "󰈹";
					brave = "󰈹";
				};
			};

			clock = {
				format = "󰥔 {:%H:%M}";
				"tooltip-format" = "<tt><small>{calendar}</small></tt>";
				calendar = {
					mode = "month";
					"mode-mon-col" = 3;
					"weeks-pos" = "right";
					"on-scroll" = 1;
					format = {
						months = "<span color='${palette.mauve}'><b>{}</b></span>";
						days = "<span color='${palette.text}'>{}</span>";
						weekdays = "<span color='${palette.overlay1}'><b>{}</b></span>";
						today = "<span color='${palette.green}'><b><u>{}</u></b></span>";
					};
				};
			};

			cpu = {
				interval = 2;
				format = "󰻠 {usage}%";
				"tooltip-format" = "Load: {load}";
			};

			memory = {
				interval = 5;
				format = "󰍛 {used:0.1f}G / {total:0.1f}G";
			};

			network = {
				interval = 3;
				"format-wifi" = "󰤨 {essid}";
				"format-ethernet" = "󰈀 {ifname}";
				"format-disconnected" = "󰤭 offline";
				"tooltip-format" = "{ifname}  {ipaddr}/{cidr}";
			};

			pulseaudio = {
				format = "{icon} {volume}%";
				"format-muted" = "󰝟 muted";
				"format-icons".default = [ "󰕿" "󰖀" "󰕾" ];
				"scroll-step" = 5;
				"on-click" = "pavucontrol";
			};

			"custom/power" = {
				format = "⏻";
				tooltip = false;
				"on-click" = "${powerMenu}";
			};
		}];

		style = ''
			@define-color base ${palette.base};
			@define-color mantle ${palette.mantle};
			@define-color crust ${palette.crust};
			@define-color surface0 ${palette.surface0};
			@define-color surface1 ${palette.surface1};
			@define-color text ${palette.text};
			@define-color subtext1 ${palette.subtext1};
			@define-color subtext0 ${palette.subtext0};
			@define-color overlay1 ${palette.overlay1};
			@define-color mauve ${palette.mauve};
			@define-color blue ${palette.blue};
			@define-color green ${palette.green};
			@define-color yellow ${palette.yellow};
			@define-color red ${palette.red};
			@define-color teal ${palette.teal};

			* {
				font-family: "${font}", monospace;
				font-size: ${toString uiFontSize}px;
				border: none;
				min-height: 0;
			}

			window#waybar {
				background: transparent;
				color: @text;
			}

			.modules-left,
			.modules-center,
			.modules-right {
				background: alpha(@base, 0.82);
				border: 1px solid alpha(@surface1, 0.9);
				border-radius: ${toString radius}px;
				margin-top: 6px;
				padding: 0 8px;
				box-shadow: 0 4px 12px rgba(0, 0, 0, 0.35);
			}

			#workspaces {
				padding: 0;
			}

			#workspaces button {
				padding: 0 10px;
				margin: 4px 2px;
				border-radius: 7px;
				background: transparent;
				color: @subtext0;
			}

			#workspaces button:hover {
				background: alpha(@surface0, 0.9);
				color: @text;
				box-shadow: none;
			}

			#workspaces button.active {
				background: @mauve;
				color: @crust;
			}

			#workspaces button.urgent {
				background: @red;
				color: @crust;
			}

			#window,
			#mpris,
			#clock,
			#cpu,
			#memory,
			#network,
			#pulseaudio,
			#custom-power {
				padding: 0 10px;
			}

			#window {
				color: @subtext1;
			}

			#clock {
				color: @text;
				font-weight: 600;
			}

			#cpu {
				color: @blue;
			}

			#memory {
				color: @green;
			}

			#network {
				color: @teal;
			}

			#pulseaudio {
				color: @yellow;
			}

			#pulseaudio.muted {
				color: @overlay1;
			}

			#mpris {
				color: @mauve;
			}

			#custom-power {
				color: @red;
				font-size: 15px;
			}

			tooltip {
				background: @base;
				border: 1px solid @surface1;
				border-radius: 8px;
			}

			tooltip label {
				color: @text;
			}
		'';
	};
}
