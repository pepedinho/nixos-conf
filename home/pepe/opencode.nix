{ ... }:

{
	xdg.configFile = {
		"opencode/opencode.json".source = ./config/opencode/opencode.json;
		"opencode/tui.json".source = ./config/opencode/tui.json;
		"opencode/cli.json".source = ./config/opencode/cli.json;
		"opencode/AGENTS.md".source = ./config/opencode/AGENTS.md;

		"opencode/agent" = {
			source = ./config/opencode/agent;
			recursive = true;
		};

		"opencode/command" = {
			source = ./config/opencode/command;
			recursive = true;
		};
	};
}
