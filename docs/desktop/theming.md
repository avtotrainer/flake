# ერთიანი სტილი — alacritty როგორც თემის წყარო

მიზანი: launcher, tray მენიუები, GTK ფანჯრები და შეტყობინებები გამოიყურებოდეს **ისევე, როგორც ტერმინალი**. ფერები და შრიფტი ხელით არ მეორდება — ისინი იკითხება `config.programs.alacritty.settings`-იდან. ტერმინალის თემის შეცვლა ავტომატურად ცვლის rofi-ს, waybar-ს (ზოლი + tray მენიუები), mako-ს და GTK-ის შრიფტს.

მიმდინარე პალიტრა: **NvChad base46 `gruvbox`** (`base_16`; ANSI განაწილება = `base46/term.lua`), ანუ nvim და ტერმინალი ერთნაირად გამოიყურება.

---

## 1. ვინ რას იღებს alacritty-იდან

| კომპონენტი | ფაილი | ფენა | რას იღებს |
|---|---|---|---|
| rofi (launcher, `mod + R`) | `home/rofi/rofi.nix` | User | შრიფტი, ფონი + opacity, ტექსტი, მონიშვნა, ლურჯი ჩარჩო |
| waybar ზოლი | `home/waybar/waybar.nix` (`colorDefs`) → `style.css` | User | `@define-color` ცვლადები: `@fg`, `@red`, `@bar_bg` … |
| waybar tray მენიუები (nm-applet, blueman) | `home/waybar/waybar.nix` (`trayMenuCss`) | User | იგივე, რაც rofi |
| mako (შეტყობინებები) | `home/mako/mako.nix` | User | შრიფტი, ფერები (გამჭვირვალობა `CC` ხელითაა) |
| GTK აპები (nm-applet დიალოგები, blueman, thunar…) | `home/gtk/gtk.nix` | User | შრიფტის ოჯახი |
| GTK თემა | `home/gtk/gtk.nix` | User | — `Gruvbox-Dark` (იგივე პალიტრა, ხელით არჩეული — თემის შეცვლისას აქაც შეცვალე) |

ყველა ეს მოდული `home/avto.nix`-ში იმპორტდება მხოლოდ `!isWSL` შემთხვევაში (GUI არ არის WSL-ზე).

### პრინციპი

```nix
let
  a = config.programs.alacritty.settings;
  c = a.colors;
in
  # c.primary.background, c.primary.foreground, c.selection.background,
  # c.normal.blue, a.font.normal.family, a.window.opacity …
```

`config` აქ Home Manager-ის config-ია — ამიტომ ეს მუშაობს მხოლოდ HM მოდულებში და მხოლოდ მაშინ, როცა alacritty-ის მოდული იმავე host-ზეა ჩართული.

---

## 2. კომპონენტები

### rofi — `home/rofi/rofi.nix`
- `programs.rofi` (HM) — პაკეტსაც აყენებს; `hyprland.nix`-ში `menu = "rofi -show drun"`.
- თემა იწერება Nix attrset-ით, `config.lib.formats.rasi.mkLiteral`-ით.
- opacity → hex alpha: `lib.toHexString (builtins.floor (opacity * 255))` → `CC`.

### waybar tray მენიუები — `home/waybar/waybar.nix`
- tray ხატულაზე კლიკის მენიუს **waybar ხატავს** (dbusmenu → GTK3 menu), არა თავად applet. ამიტომ სტილი waybar-ის CSS-შია: `menu`, `menuitem`, `menuitem:hover`, `separator`.
- `style = colorDefs + builtins.readFile ./style.css + trayMenuCss;` — ფერის ცვლადები + სტატიკური CSS + გენერირებული ბლოკი.
- `style.css`-ში hex არ იწერება, მხოლოდ `@yellow`, `@fg` …; `colorDefs` მათ alacritty-იდან განსაზღვრავს.
- `@define-color` მხოლოდ ფერს იღებს — opacity ცალკე ცვლადად არ გამოდის, ამიტომ `@bar_bg = alpha(bg, opacity)` პირდაპირ Nix-ში ითვლება.

### GTK — `home/gtk/gtk.nix`
- `gtk.theme` = `gruvbox-gtk-theme.override { colorVariants = [ "dark" ]; }`, სახელი `Gruvbox-Dark` (სახელი პაკეტის `share/themes/`-ში ჩანს).
- `gtk.font.name` alacritty-იდან, ზომა `11` — ტერმინალის 14.25pt GUI-ში ზედმეტად დიდია.
- `gtk.gtk4.theme = null` + `dconf … color-scheme = "prefer-dark"` — GTK4/libadwaita თემას არ კითხულობს, მუქ რეჟიმს dconf-ით იღებს.
- კურსორი (`Bibata-Modern-Ice`) აქ არის — GTK-ის ყველაფერი ერთ ფაილში.

### mako — `home/mako/mako.nix`
- notification daemon (`org.freedesktop.Notifications`), D-Bus-ით აქტიურდება.
- `anchor = "top-center"`, `sort = "+time"` (ძველი ზემოთ, ახალი ქვემოდან ემატება — "ფარდა"), `margin = "6"`.
- `urgency=critical` — წითელი ჩარჩო, თავისით არ ქრება.
- `libnotify` (`notify-send`) იქვეა.

### Hyprland — `modules/nixos/hyprland.nix`

```lua
---- WINDOW RULES ----
hl.window_rule({                       -- blueman Devices / Local Services
    name = "blueman-float",
    match = { class = "^(blueman-manager|blueman-services)$" },
    float = true, center = true, size = "640 460",
})
hl.layer_rule({                        -- mako: ზემოდან ჩამოშლა
    name = "notifications-slide",
    match = { namespace = "^notifications$" },
    animation = "slide top",
})
```

| პარამეტრი | მნიშვნელობა | სად |
|---|---|---|
| `gaps_out` (ფანჯარა ↔ ეკრანის კიდე) | `2` | `hyprland.nix` → `general` |
| `gaps_in` (ფანჯარა ↔ ფანჯარა) | `4` | იქვე |
| ტერმინალის ტექსტი ↔ ჩარჩო | `padding = { x = 4; y = 4; }` | `home/alacritty/alacritty.nix` |

---

## 3. ცოცხლად გამოცდა rebuild-მდე

ჯერ ნახე, მერე ჩაწერე კონფიგში:

```bash
hyprctl eval 'hl.config({ general = { gaps_out = 6 } })'          # Hyprland-ის ნებისმიერი ოფცია
hyprctl eval 'hl.window_rule({ name = "t", match = { class = "^foo$" }, float = true })'
alacritty msg config -w -1 'window.padding.x=4' 'window.padding.y=4'   # ყველა ღია ტერმინალზე
hyprctl reload                                                     # დროებითის გაუქმება
```

ფანჯრის class-ის გასაგებად: `hyprctl clients`.

---

## 4. შემოწმება

```bash
# გენერირებული ფაილები build-მდე
nix build --no-link --print-out-paths \
  '.#nixosConfigurations.laptop.config.home-manager.users.avto.home.file."/home/avto/.config/rofi/config.rasi".source'
nix eval --raw .#nixosConfigurations.laptop.config.home-manager.users.avto.programs.waybar.style

# rebuild-ის შემდეგ
notify-send "ტესტი" "mako"
makoctl list
systemctl --user restart nm-applet.service        # GTK აპები თემას გადატვირთვისას იღებენ
pkill waybar; waybar >/dev/null 2>&1 & disown
```

---

## 5. Pitfalls

| შეცდომა | რატომ ხდება | სწორი გზა |
|---|---|---|
| ფერების ხელით კოპირება rofi/mako/CSS-ში | ტერმინალის თემის შეცვლისას ყველაფერი ცალ-ცალკე ფუჭდება | `config.programs.alacritty.settings`-იდან კითხვა |
| `@define-color opacity 0.8` waybar CSS-ში | `@define-color` მხოლოდ ფერს იღებს — CSS არ იტვირთება | `@define-color bar_bg alpha(#282828, 0.8)` Nix-ში |
| tray მენიუს სტილი nm-applet-ის GTK თემით | მენიუ waybar-ის პროცესშია, applet-ის არა | waybar-ის CSS: `menu`, `menuitem` |
| შეტყობინებები ნახევარ ეკრანს იკავებს | notification daemon არ არის — Chrome საკუთარ ჩვეულებრივ ფანჯრებს ხსნის, Hyprland მათ tile-ავს | daemon (mako), არა window rule |
| `notify-send: command not found` | `libnotify` არ არის დაყენებული | `home.packages = [ pkgs.libnotify ]` |
| mako ახალი rebuild-ის შემდეგ "not activatable" | dbus-broker-მა ახალი service ფაილი ჯერ არ წაიკითხა | `systemctl --user start mako.service` ან ხელახალი login |
| `programs.rofi.extraConfig` / `programs.rofi.font` warning | HM-ში გადარქმეულია | `programs.rofi.settings` (შიგნით `font`) |
| GTK4 თემის warning (`stateVersion < 26.05`) | ძველი gtk.css ჩანაცვლება GTK4-ზე | `gtk.gtk4.theme = null` + dconf `prefer-dark` |
| GTK თემა არ შეიცვალა ღია აპში | GTK settings-ს გაშვებისას კითხულობს | აპის/applet-ის გადატვირთვა ან re-login |
| ტერმინალის შრიფტის ზომა GTK-ში | 14pt მენიუებსა და დიალოგებში ძალიან დიდია | ოჯახი alacritty-იდან, ზომა ცალკე (`11`) |
| `pkill -f blueman-manager` ტერმინალიდან | `-f` ბრძანების ხაზს ამოწმებს — შეიძლება საკუთარი shell მოკლას | `pkill -f '[.]blueman-manager-wrapped'` ან PID-ით |
