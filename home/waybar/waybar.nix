{ config, ... }:

let
  # tray მენიუები (nm-applet, blueman) — ფერები და შრიფტი alacritty-იდან, rofi-ს მსგავსად
  a = config.programs.alacritty.settings;
  c = a.colors;

  # style.css-ის ფერის ცვლადები — ტერმინალის თემის შეცვლა ზოლსაც ცვლის
  colorDefs = ''
    @define-color bg      ${c.primary.background};
    @define-color fg      ${c.primary.foreground};
    @define-color sel     ${c.selection.background};
    @define-color red     ${c.normal.red};
    @define-color green   ${c.normal.green};
    @define-color yellow  ${c.normal.yellow};
    @define-color blue    ${c.normal.blue};
    @define-color magenta ${c.normal.magenta};
    @define-color cyan    ${c.normal.cyan};
    @define-color bar_bg  alpha(${c.primary.background}, ${toString a.window.opacity});
  '';

  trayMenuCss = ''

    /* ── tray მენიუები: გენერირებულია waybar.nix-ში alacritty-ის settings-იდან ── */
    menu {
      background-color: alpha(${c.primary.background}, ${toString a.window.opacity});
      color: ${c.primary.foreground};
      font-family: "${a.font.normal.family}";
      font-size: 14px;
      border: 2px solid ${c.normal.blue};
      border-radius: 6px;
      padding: 6px;
    }
    menu menuitem {
      padding: 4px 8px;
      border-radius: 4px;
    }
    menu menuitem:hover {
      background-color: ${c.selection.background};
    }
    menu menuitem:disabled {
      color: ${c.bright.black};
    }
    menu separator {
      background-color: ${c.normal.black};
      min-height: 1px;
      margin: 4px 0;
    }
  '';
in
{
  # ─────────────────────────────────────────────
  # Waybar scripts (source of truth)
  # ─────────────────────────────────────────────
  xdg.configFile."waybar/scripts/kbdc.sh" = {
    source = ./scripts/kbdc.sh;
    executable = true;
  };

  xdg.configFile."waybar/scripts/kbd-toggle.sh" = {
    source = ./scripts/kbd-toggle.sh;
    executable = true;
  };

 xdg.configFile."waybar/scripts/confirm-shutdown.sh" = {
    source = ./scripts/confirm-shutdown.sh;
    executable = true;
  };

 xdg.configFile."waybar/scripts/power-icon.sh" = {
    source = ./scripts/power-icon.sh;
    executable = true;
  };
  
 xdg.configFile."waybar/scripts/confirm-reboot.sh" = {
    source = ./scripts/confirm-reboot.sh;
    executable = true;
  };

  programs.waybar = {
    enable = true;

    # ფერის ცვლადები + style.css + tray მენიუების გენერირებული სტილი
    style = colorDefs + builtins.readFile ./style.css + trayMenuCss;

    settings = {
      mainBar = {
        layer = "top";
        position = "top";

        modules-left = [
          "hyprland/workspaces"
          "hyprland/window"
        ];

        modules-center = [
          "clock"
        ];

        modules-right = [
          "cpu"
          "memory"
          "custom/separator"
          "pulseaudio"
          "custom/separator"
          "battery"
          "custom/separator"
          "custom/kbd"
          "custom/separator"
          "tray"
          "custom/separator"
          "custom/power"
        ];

        clock = {
          format = "{:%Y-%m-%d %H:%M:%S}";
          tooltip = true;
        };

        cpu = {
          format = " {usage}%";
          interval = 2;
        };

        memory = {
          format = " {used:0.2f}/{total:0.2f}GB";
          interval = 2;
        };

        "custom/separator" = {
          format = "|";
          tooltip = false;
        };

        "custom/kbd" = {
          exec = "~/.config/waybar/scripts/kbdc.sh";
          interval = 1;
          return-type = "json";
          on-click = "~/.config/waybar/scripts/kbd-toggle.sh";
          tooltip = "Click to switch language";
        };

        "custom/power" = {

          exec = "~/.config/waybar/scripts/power-icon.sh";
          interval = 1;
          return-type = "json";
          
          # მარცხენა კლიკი → გამორთვა

          on-click = "~/.config/waybar/scripts/confirm-shutdown.sh";

          # მარჯვენა კლიკი → გადატვირთვა

          on-click-right = "~/.config/waybar/scripts/confirm-reboot.sh";
        };

        # nm-applet / blueman-applet ხატულები
        tray = {
          icon-size = 16;
          spacing = 8;
        };

        pulseaudio = {
          format = "  {volume}%";
          format-muted = " Muted";
          on-click = "pavucontrol";
        };

        battery = {
          bat = "BAT0";
          interval = 30;

          states = {
            good = 80;
            warning = 30;
            critical = 15;
          };

          format = "{icon}";
          format-charging = "🔌 {icon}";
          format-full = "🔋 ";
          format-icons = [ "" "" "" "" "" ];
          tooltip = true;
        };
      };
    };
  };
}

