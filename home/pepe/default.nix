{ config, pkgs, ... }:

{
	imports = [
		./zsh.nix
		./hyprland.nix
		./ghostty.nix
		./btop.nix
		./mako.nix
		./waybar.nix
		./wofi.nix
		./hyprpaper.nix
		./hypridle.nix
		./hyprlock.nix
		./zellij.nix
		./fastfetch.nix
		./opencode.nix
		./neovim.nix
	];

	home.username = "pepe";
	home.homeDirectory = "/home/pepe";
	home.stateVersion = "26.11";

	home.packages = with pkgs; [
		neovim
		zellij
		btop
		htop
		lazygit
		gh
		opencode
		uv
		eza
		fzf
		fastfetch
		rust-analyzer
		lua-language-server
		wgsl-analyzer
		zls
		tree-sitter
		gcc
	];
}
