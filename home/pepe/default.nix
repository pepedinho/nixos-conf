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
	];
}
