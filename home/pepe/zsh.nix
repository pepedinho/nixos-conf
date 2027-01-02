{ pkgs, ... }:

{
	programs.zsh = {
		enable = true;

		oh-my-zsh = {
			enable = true;
			plugins = [ "git" "web-search" ];
			theme = "";
		};

		autosuggestion.enable = true;
		syntaxHighlighting.enable = true;

		shellAliases = {
			vim = "nvim";
			vi = "nvim";
			ls = "eza --no-user --no-time --git -s type";
			lt = "ls --tree";
			c = "clear";
			op = "ls | fzf > /tmp/f && < /tmp/f xargs -n 1 nvim ; rm /tmp/f";
			opk = "fzf > /tmp/f && < /tmp/f xargs -n 1 nvim ; rm /tmp/f";
		};

		sessionVariables = {
			EDITOR = "nvim";
			XCURSOR_SIZE = "24";
			GDK_SCALE = "1";
			GDK_DPI_SCALE = "1";
			GHOSTTY_SCALE = "1";
		};

		initContent =  ''
			fastfetch
		'';
	};

	# prompt
	programs.starship = {
		enable = true;
		enableZshIntegration = true;
	};

	programs.zoxide = {
		enable = true;
		enableZshIntegration = true;
		options = ["--cmd cd"];
	};

	programs.direnv = {
		enable = true;
		enableZshIntegration = true;
		nix-direnv.enable = true;
		enableGitIntegration = true;
		silent = true;
		config = {
			global = {
				hide_env_diff = true;
			};
		};
	};

	xdg.configFile."starship.toml".source = ./config/starship.toml;
}
