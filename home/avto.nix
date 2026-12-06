{ pkgs, osConfig, lib, ... }:

let
  isWSL = (osConfig ? wsl) && (osConfig.wsl.enable or false);
in
{
  home.username = "avto";
  home.homeDirectory = "/home/avto";

  home.sessionVariables = {
    HOSTNAME_FROM_FLAKE = osConfig.networking.hostName;

    EDITOR = "nvim";
    VISUAL = "nvim";
    NVIM_APPNAME = "nvim";

    # XCURSOR_* აქ არ იწერება — კურსორი Desktop-ის ნაწილია: modules/nixos/hyprland.nix
  };

  imports =
    [
      ./nvim/nvim.nix
      ./zsh/zsh.nix
      ./direnv/direnv.nix
      ./ssh/delltc.nix
    ]
    ++ lib.optionals (!isWSL) [
      ./config/config.nix
      ./alacritty/alacritty.nix
      ./rofi/rofi.nix
      ./gtk/gtk.nix
      ./mako/mako.nix
      ./waybar/waybar.nix
    ];

  # git — programs.git.enable აყენებს
  home.packages = with pkgs; [
    jq
    tree
    ripgrep
    tmux
    vifm

    # Claude Code (CLI) — overlay: modules/nixos/overlays.nix, დოკ.: docs/tools/claude-code.md
    claude-code
  ];

  programs.git.enable = true;

  home.stateVersion = "25.11";
}
