{ pkgs, ... }:

{
	xdg.configFile = {
		"zellij/config.kdl".source = ./config/zellij/config.kdl;

		"zellij/layouts" = {
			source = ./config/zellij/layouts;
			recursive = true;
		};

		"zellij/themes" = {
			source = ./config/zellij/themes;
			recursive = true;
		};

		"zellij/plugins/zjstatus.wasm".source = pkgs.fetchurl {
			url = "https://github.com/dj95/zjstatus/releases/download/v0.25.0/zjstatus.wasm";
			hash = "sha256-KCzqshnlbhkIyfrDOQckH+bD4e99hfqrPl9DjO+HuP4=";
		};

		"zellij/plugins/zjstatus-hints.wasm".source = pkgs.fetchurl {
			url = "https://github.com/b0o/zjstatus-hints/releases/download/v0.1.4/zjstatus-hints.wasm";
			hash = "sha256-k2xV6QJcDtvUNCE4PvwVG9/ceOkk+Wa/6efGgr7IcZ0=";
		};
	};
}
