{ config, pkgs, lib, ... }:

{
  imports = [
    ./hardware.nix
    ./storage-hdd.nix
    ./wallpaper.nix
    ./wifi/mes.nix


    ../../modules/nixos/base.nix
    ../../modules/nixos/overlays.nix
    ../../modules/nixos/boot-silent.nix
    ../../modules/nixos/power.nix
    ../../modules/nixos/bluetooth.nix
    ../../modules/nixos/audio.nix
    ../../modules/nixos/graphics-intel.nix
    ../../modules/nixos/fonts.nix
    ../../modules/nixos/hyprland.nix
    ../../modules/nixos/sudo-askpass.nix
    ../../modules/nixos/ssh.nix
    ../../modules/nixos/ssl.nix
    ../../modules/nixos/gnupg.nix


    ../../modules/nixos/locale.nix
    ../../modules/nixos/printing.nix
    
    ../../modules/nixos/keyboard-georgian.nix


    ../../modules/nixos/tailscale.nix


    ../../profiles/nixos/laptop.nix
    ../../profiles/nixos/dev.nix

    ../../users/users.nix
    ../../users/avto.nix
  ];

  networking.hostName = "delltc";

  # ----------------------------
  # Networking (delltc)
  # ----------------------------
  networking.networkmanager.enable = true;

  # ----------------------------
  # Bootloader behavior
  # ----------------------------
  boot.loader.systemd-boot.configurationLimit = lib.mkForce 20;
  boot.loader.timeout = lib.mkForce 1;

  # ----------------------------
  # System packages (delltc)
  # ----------------------------
  environment.systemPackages = with pkgs; [
    python314
    # python3 = 3.12 (3.14 → `python3.14`). doc ამოღებულია: python312-ის დოკუმენტაცია
    # nixpkgs-ში build-ზე ვარდება, NixOS კი systemPackages-ს doc-საც უყენებს.
    (builtins.removeAttrs (lib.hiPrio python312) [ "doc" ])
    direnv
    gnumake
  ];

  system.stateVersion = "25.11";
}

