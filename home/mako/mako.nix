{ config, pkgs, ... }:

# mako — notification daemon (org.freedesktop.Notifications).
# მის გარეშე Chrome და სხვები შეტყობინებებს ჩვეულებრივ ფანჯრებად ხსნიან,
# რომლებიც Hyprland-ში tile-დება (ეკრანის ნახევარი). mako layer-shell popup-ს
# აჩვენებს — ფანჯარა არ არის, tiling-ში არ ერევა.
# სტილი alacritty-იდან, ისევე როგორც rofi/tray მენიუებში.

let
  a = config.programs.alacritty.settings;
  c = a.colors;
in
{
  # notify-send — შეტყობინების გაგზავნა ტერმინალიდან/სკრიპტებიდან
  home.packages = [ pkgs.libnotify ];

  services.mako = {
    enable = true;

    settings = {
      anchor = "top-center";

      # "ფარდა": ძველი ზემოთ რჩება, ახალი ქვემოდან ემატება (ზემოდან ქვემოთ წყობა).
      # ჩამოშლის ანიმაცია Hyprland-ის layer_rule-შია (modules/nixos/hyprland.nix).
      sort = "+time";
      layer = "overlay";
      margin = "6";   # დაშორება შეტყობინებებს შორის

      width = 420;
      padding = "12";
      border-size = 2;
      border-radius = 6;

      font = "${a.font.normal.family} 12";
      background-color = "${c.primary.background}CC";   # 0.8 გამჭვირვალობა, როგორც ტერმინალს
      text-color = c.primary.foreground;
      border-color = c.normal.blue;
      progress-color = "over ${c.selection.background}";

      default-timeout = 5000;
      max-visible = 5;

      # სასწრაფო შეტყობინებები: წითელი ჩარჩო და არ ქრება თავისით
      "urgency=critical" = {
        border-color = c.normal.red;
        default-timeout = 0;
      };
    };
  };
}
