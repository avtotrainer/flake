{ config, pkgs, lib, ... }:

{
  imports = [
    ./hardware.nix

    ../../modules/nixos/base.nix
    ../../modules/nixos/overlays.nix
    ../../modules/nixos/locale.nix

    ../../users/users.nix
    ../../users/avto.nix
  ];

  networking.hostName = "wsl";

  # ----------------------------------------
  # WSL CORE
  # ----------------------------------------
  wsl.enable = true;
  wsl.defaultUser = "avto";

  # ----------------------------------------
  # Override laptop-only TTY autologin from base.nix
  # (WSL-ში getty არ გვჭირდება)
  # ----------------------------------------
  services.getty.autologinUser = lib.mkForce null;

  # ----------------------------------------
  # Password: Repo-დან გადაწყდეს, WSL-ზე კი sudo იმუშაოს
  # (დროებითი, სწრაფი გზა)
  # ----------------------------------------
  users.mutableUsers = true;
  users.users.avto.initialPassword = "2";

  # ----------------------------------------
  # Minimal CLI + Neovim deps (system-level)
  # ----------------------------------------
  environment.systemPackages = with pkgs; [
    git
    tmux
    neovim

    # NvChad practical deps
    ripgrep
    fd
    gcc
    gnumake
    unzip
    nodejs_22
    go
    python3
    # python3 = 3.12 (3.14 → `python3.14`). doc ამოღებულია: python312-ის დოკუმენტაცია
    # nixpkgs-ში build-ზე ვარდება, NixOS კი systemPackages-ს doc-საც უყენებს.
    (builtins.removeAttrs (lib.hiPrio python312) [ "doc" ])
  ];

  system.stateVersion = "25.11";
}

