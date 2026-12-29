{ pkgs, lib, ... }:

let
	inherit (lib) generators optional range removePrefix;
	inherit (import ../../modules/vars.nix) keyboardLayout;

	theme = import ../../modules/theme.nix;
	inherit (theme) palette gaps radius borderSize opacity;

	lua = generators.mkLuaInline;
	
	rgba = color: alpha: "rgba(${removePrefix "#" color}${alpha})";

	bind = keys: action: opts: {
		_args = [ keys (lua action) ] ++ optional (opts != { }) opts;
	};
	bind' = keys: action: bind keys action { };

	exec = cmd: "hl.dsp.exec_cmd([[${cmd}]])";

	focus = dir: ''hl.dsp.focus({ direction = "${dir}" })'';
	moveWin = dir: ''hl.dsp.window.move({ direction = "${dir}" })'';
	focusMonitor = dir: ''hl.dsp.focus({ monitor = "${dir}" })'';
	moveToMonitor = dir: ''hl.dsp.window.move({ monitor = "${dir}" })''; 
in
{
	wayland.windowManager.hyprland = {
		enable = true;
		configType = "lua";

		package = null;
		portalPackage = null;

		# UWSM already manage systemd session
		systemd.enable = false;

		settings = {
			env = [
				{ _args = [ "ELECTRON_OZONE_PLATFORM_HINT" "auto" ]; }
				{ _args = [ "QT_QPA_PLATFORM" "wayland"]; }
				{ _args = [ "QT_QPA_PLATFORMTHEME" "gtk3" ]; }
        		{ _args = [ "QT_WAYLAND_DISABLE_WINDOWDECORATION" "1" ]; }
				{ _args = [ "XCURSOR_SIZE" "24" ]; }
				{ _args = [ "HYPRCURSOR_SIZE" "24" ]; }
			];

			config = {
				general = {
					gaps_in = gaps.inner;
					gaps_out = gaps.outer;
					border_size = borderSize;
					col = {
						active_border = rgba palette.mauve "ff";
						inactive_border = rgba palette.surface1 "ff";
					};
					resize_on_border = false;
					allow_tearing = false;
					layout = "dwindle";
				};

				decoration = {
					rounding = radius;
					rounding_power = 2;
					active_opacity = opacity.active;
					inactive_opacity = opacity.inactive;
					shadow = {
						enabled = true;
						range = 12;
						render_power = 3;
						color = rgba palette.crust "cc";
					};
					blur = {
						enabled = true;
						size = 6;
						passes = 2;
						vibrancy = 0.1696;
					};
				};

				animations = { enabled = true; };
				dwindle = { preserve_split = true; };
				master = { new_status = "master"; };
				misc = {
					force_default_wallpaper = 0;
					disable_hyprland_logo = true;
				};
				input = {
					kb_layout = keyboardLayout;
					follow_mouse = 1;
					sensitivity = 0;
					touchpad = { natural_scroll = false; };
				};
				cursor = { sync = true; };
			};

			bind =
				let
				  dirs = [
					{ letter = "H"; key = "left"; dir = "left"; }
					{ letter = "L"; key = "right"; dir = "right"; }
					{ letter = "K"; key = "up"; dir = "up"; }
					{ letter = "J"; key = "down"; dir = "down"; }
				  ];
				in
				[
				  # --- Applications ---
				  (bind' "SUPER + RETURN" (exec "ghostty"))
				  (bind' "SUPER + B" (exec "brave"))
				  (bind' "SUPER + E" (exec "nautilus"))
				  (bind' "SUPER + R" (exec "wofi --show drun"))
				  (bind' "SUPER + L" (exec "hyprlock"))
				  (bind' "SUPER + ALT + L" (exec "hyprlock"))

				  # --- Screenshots ---
				  (bind' "SUPER + P" (exec ''grim -g "$(slurp)" - | wl-copy''))
				  (bind' "SUPER + SHIFT + P" (exec ''grim -g "$(slurp)" - | swappy -f -''))
				  (bind' "SUPER + CTRL + P" (exec "grim - | wl-copy"))

				  # --- Windows ---
				  (bind' "SUPER + Q" "hl.dsp.window.close()")
				  (bind' "SUPER + T" "hl.dsp.window.float()")
				  (bind' "SUPER + SHIFT + V" "hl.dsp.window.float()")
				  (bind' "SUPER + F" ''hl.dsp.window.fullscreen({ mode = "maximized" })'')
				  (bind' "SUPER + SHIFT + F" "hl.dsp.window.fullscreen()")
				  (bind' "SUPER + C" "hl.dsp.window.center()")
				  (bind' "SUPER + W" "hl.dsp.group.toggle()")
				  (bind "SUPER + minus" ''hl.dsp.window.resize({ x = -50, y = 0, relative = true })'' { repeating = true; })
				  (bind "SUPER + equal" ''hl.dsp.window.resize({ x = 50, y = 0, relative = true })'' { repeating = true; })

				  # --- Mouse ---
				  (bind "SUPER + mouse:272" "hl.dsp.window.drag()" { mouse = true; })
				  (bind "SUPER + mouse:273" "hl.dsp.window.resize()" { mouse = true; })
				  (bind' "SUPER + mouse_down" ''hl.dsp.focus({ workspace = "e+1" })'')
				  (bind' "SUPER + mouse_up" ''hl.dsp.focus({ workspace = "e-1" })'')
				  (bind' "SUPER + CTRL + mouse_down" ''hl.dsp.window.move({ workspace = "e+1", follow = false })'')
				  (bind' "SUPER + CTRL + mouse_up" ''hl.dsp.window.move({ workspace = "e-1", follow = false })'')

				  # --- Screens ---
				  (bind' "SUPER + SHIFT + left" (focusMonitor "left"))
				  (bind' "SUPER + SHIFT + right" (focusMonitor "right"))
				  (bind' "SUPER + CTRL + SHIFT + left" (moveToMonitor "left"))
				  (bind' "SUPER + CTRL + SHIFT + right" (moveToMonitor "right"))

				  (bind' "SUPER + TAB" ''hl.dsp.focus({ workspace = "previous" })'')

				  (bind' "CTRL + ALT + Delete" "hl.dsp.exit()")

				  (bind "XF86AudioRaiseVolume" (exec "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+") { locked = true; repeating = true; })
				  (bind "XF86AudioLowerVolume" (exec "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-") { locked = true; repeating = true; })
				  (bind "XF86AudioMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") { locked = true; repeating = true; })
				  (bind "XF86AudioMicMute" (exec "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle") { locked = true; repeating = true; })
				  (bind "XF86MonBrightnessUp" (exec "brightnessctl -e4 -n2 set 5%+") { locked = true; repeating = true; })
				  (bind "XF86MonBrightnessDown" (exec "brightnessctl -e4 -n2 set 5%-") { locked = true; repeating = true; })
				  (bind "XF86AudioNext" (exec "playerctl next") { locked = true; })
				  (bind "XF86AudioPrev" (exec "playerctl previous") { locked = true; })
				  (bind "XF86AudioPlay" (exec "playerctl play-pause") { locked = true; })
				  (bind "XF86AudioPause" (exec "playerctl play-pause") { locked = true; })
				]
				++ map (d: bind' "SUPER + ${d.letter}" (focus d.dir)) dirs
				++ map (d: bind' "SUPER + ${d.key}" (focus d.dir)) dirs
				++ map (d: bind' "SUPER + CTRL + ${d.letter}" (moveWin d.dir)) dirs
				++ map (d: bind' "SUPER + CTRL + ${d.key}" (moveWin d.dir)) dirs
				++ map (i: bind' "SUPER + ${toString i}" ''hl.dsp.focus({ workspace = ${toString i} })'') (range 1 9)
				++ map (i: bind' "SUPER + CTRL + ${toString i}" ''hl.dsp.window.move({ workspace = ${toString i}, follow = false })'') (range 1 9);

			  # run desktop service at the session init
			  on = {
				_args = [
				  "hyprland.start"
				  (lua ''
					function()
					  hl.exec_cmd("waybar")
					  hl.exec_cmd("mako")
					  hl.exec_cmd("hyprpolkitagent")
					end
				  '')
				];
			  };
		};
	};
}
