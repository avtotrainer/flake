{ pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    enableCompletion = true;

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "sudo"
        "z"
      ];
    };

    initContent = ''
      # direnv hook აქ არ იწერება — მას home/direnv/direnv.nix (programs.direnv) ამატებს

      # ── Powerlevel10k theme ──────────────────────
      source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme

      # User-selected prompt config
      source ~/.p10k.zsh
    '';
  };

  home.packages = with pkgs; [
    zsh-powerlevel10k
  ];

  home.file.".p10k.zsh".source = ./p10k.zsh;
}

