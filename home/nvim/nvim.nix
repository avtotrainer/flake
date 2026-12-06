{ pkgs, config, lib, osConfig, ... }:

let
  isWSL = (osConfig ? wsl) && (osConfig.wsl.enable or false);

  devMode = true;

  nvchadDevPath = "${config.home.homeDirectory}/Projects/nvchad-2.5-config";

  nvchadPinned = pkgs.fetchgit {
    url = "https://github.com/avtotrainer/nvchad-2.5-config.git";
    rev = "5cab1149242dbf9b0f9e43545e3329f80252fe9c";
    hash = "sha256-QwV9SMx3KcLdesEYCiP9tNPXnE+E1GlEfuLztpo01LY=";
  };
in
{
  programs.neovim = {
    enable = true;

    viAlias = true;
    vimAlias = true;
    defaultEditor = true;

    withNodeJs = true;
    withPython3 = true;
    withRuby = true;

    extraPython3Packages = ps: [ ps.pynvim ];

    # HM-ის init.lua (provider-ები) ~/.config/nvim-ში აღარ იწერება — wrapper-ის --cmd-ით
    # იტვირთება. ასე ~/.config/nvim მთლიანად NvChad-ის კონფიგს ეკუთვნის.
    sideloadInitLua = true;
  };

  # NvChad კონფიგი (avtotrainer/nvchad-2.5-config, ბრენჩი windows — Linux/Windows საერთო).
  # მთელი დირექტორია ერთი symlink-ით, recursive-ის გარეშე: recursive = true HM-ს
  # dev რეპოს ფაილებს /nix/store-ის symlink-ებით ანაცვლებინებდა.
  xdg.configFile."nvim".source =
    if devMode
    then config.lib.file.mkOutOfStoreSymlink nvchadDevPath
    else nvchadPinned;


  # git, curl, gzip, gnutar, gnumake, python, nodejs, go — System Layer-შია (არ მეორდება)
  home.packages = with pkgs; [
    unzip

    ripgrep
    fd
    fzf

    gcc
    tree-sitter   # nvim-treesitter (main): parser-ებს tree-sitter CLI + gcc აწყობს
    cmake
    pkg-config

    nil
    lua-language-server
    stylua
    marksman

    shellcheck
    shfmt
    bash-language-server

    ruff
    black
    pyright

    typescript-language-server
    vscode-langservers-extracted
    prettier
    prettierd
    yaml-language-server
    taplo

    gopls
    rustc
    cargo
    rust-analyzer

    # Copilot (copilot.lua) — NixOS-ზე ჩამოტვირთული binary არ ეშვება; copilot.lua
    # PATH-ში ამას პოულობს (lua/plugins/copilot.lua). unfree — allowUnfree base.nix-შია.
    copilot-language-server
  ]
  # GUI/desktop — WSL-ზე არ გვჭირდება (clipboard Windows-ისაა, steam-run — GUI/FHS)
  ++ lib.optionals (!isWSL) [
    xclip
    wl-clipboard
    steam-run
  ];
}
