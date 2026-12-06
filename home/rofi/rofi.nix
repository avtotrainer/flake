{ config, lib, ... }:

# rofi — launcher (mod + R) და dmenu-ს ფანჯრები.
# შრიფტი და ფერები პირდაპირ alacritty-ის settings-იდან იკითხება, ამიტომ
# ტერმინალის თემის შეცვლა rofi-საც ავტომატურად შეცვლის (ერთი წყარო).

let
  a = config.programs.alacritty.settings;
  c = a.colors;
  inherit (config.lib.formats.rasi) mkLiteral;

  # alacritty-ის window.opacity (0.8) → hex alpha ("CC"), რომ ფონი ერთნაირად გამჭვირვალე იყოს
  alpha = lib.toHexString (builtins.floor (a.window.opacity * 255));
  bg = mkLiteral "${c.primary.background}${alpha}";
  fg = mkLiteral c.primary.foreground;
  sel = mkLiteral c.selection.background;
  accent = mkLiteral c.normal.blue;
in
{
  programs.rofi = {
    enable = true;

    settings = {
      # rofi-ს ფორმატი: "Family Size"
      font = "${a.font.normal.family} ${toString (builtins.floor a.font.size)}";
      show-icons = true;
      drun-display-format = "{name}";
    };

    theme = {
      "*" = {
        background-color = mkLiteral "transparent";
        text-color = fg;
      };
      window = {
        background-color = bg;
        border = mkLiteral "2px";
        border-color = accent;
        border-radius = mkLiteral "6px";
        width = mkLiteral "40%";
        padding = mkLiteral "12px";
      };
      inputbar = {
        spacing = mkLiteral "8px";
        padding = mkLiteral "0 0 8px 0";
        children = map mkLiteral [ "prompt" "entry" ];
      };
      prompt.text-color = accent;
      listview = {
        lines = 10;
        scrollbar = false;
      };
      element = {
        padding = mkLiteral "4px 8px";
        spacing = mkLiteral "8px";
        border-radius = mkLiteral "4px";
      };
      "element selected" = {
        background-color = sel;
      };
      "element-text, element-icon" = {
        text-color = mkLiteral "inherit";
      };
    };
  };
}
