# Autostart — workspace-ები ჩართვისას

Hyprland-ში შესვლისას ავტომატურად იხსნება ოთხი workspace. ყველაფერი `modules/nixos/hyprland.nix`-შია (System Layer — WM-ის ქცევა).

| workspace | რა | როგორ ხვდება იქ |
|---|---|---|
| 1 | Chrome | `exec_cmd(browser, { workspace = "1" })` |
| 2 | ტერმინალი | `exec_cmd(terminal, { workspace = "2 silent" })` |
| 3 | Claude Code ტერმინალში (`~/Flake`) | `exec_cmd(…, { workspace = "3 silent" })` |
| 4 | Claude (Chrome-ის აპი, rofi-ში "Claude") | **window rule** `claude-app-ws4` |

---

## 1. კოდი

```lua
---- APPLICATION VARIABLES ----
local claudeApp = "google-chrome-stable '--profile-directory=Profile 12' --app-id=fmpnliohjhemenmnlpbfagaolkdacoja"

---- WINDOW RULES ----
hl.window_rule({
    name      = "claude-app-ws4",
    match     = { class = "^chrome-fmpnliohjhemenmnlpbfagaolkdacoja-.*$" },
    workspace = "4 silent",
})

---- AUTOSTART ----
hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user restart wireplumber")

    hl.exec_cmd(terminal, { workspace = "2 silent" })
    hl.exec_cmd(browser,  { workspace = "1" })
    hl.exec_cmd(terminal .. " --working-directory ~/Flake -e zsh -ic 'claude; exec zsh'", { workspace = "3 silent" })
    hl.exec_cmd(claudeApp)
end)
```

- `hyprland.start` — სრულდება **ერთხელ**, სესიის დაწყებისას. `hyprctl reload` და `nixos-rebuild switch` მას თავიდან არ უშვებს.
- `silent` — ფანჯარა იქ იხსნება, მაგრამ ფოკუსი იქ არ გადადის. workspace 1-ს `silent` არ აქვს, ამიტომ შესვლის შემდეგ Chrome ჩანს.
- `zsh -ic 'claude; exec zsh'` — `claude`-დან გასვლისას ტერმინალი არ იხურება, shell რჩება. `-i` — ინტერაქტიული zsh (`.zshrc`, prompt).
- `~` აქ მუშაობს, რადგან `exec_cmd` ბრძანებას shell-ით უშვებს.

nm-applet აქ **არ არის** — ის systemd user service-ით ეშვება (`programs.nm-applet.enable`), იხ. `docs/network/networkmanager.md`.

blueman-applet-იც აქ **არ არის** — `services.blueman.enable` აყენებს `/etc/xdg/autostart/blueman.desktop`-ს, UWSM კი XDG autostart-ს systemd-ით უშვებს (`app-blueman@autostart.service`).

| ტიპური შეცდომა | რატომ არასწორია | სწორი გზა |
|---|---|---|
| `hl.exec_cmd("blueman-applet")` autostart-ში | XDG autostart ისედაც უშვებს → ორი გაშვება, მეორე ~1 წამში კვდება | autostart-ში არ ვწერთ; შემოწმება: `systemctl --user status app-blueman@autostart.service` |

---

## 2. რატომ workspace 4 — window rule-ით

`exec_cmd`-ის `{ workspace = … }` ფანჯარას გაშვებული პროცესის **PID**-ით ცნობს. Chrome-ის აპი (`--app-id`) ახალ პროცესად არ რჩება: ის ფანჯარას უკვე გაშვებულ Chrome-ს გადასცემს და თვითონ გადის. ფანჯარა სხვა PID-ით ჩნდება → წესი არ ერგება → ფანჯარა მიმდინარე workspace-ზე იხსნება.

window rule კი ფანჯარას **class**-ით ცნობს, PID არ აინტერესებს. გვერდითი ეფექტი: Claude-ის აპი workspace 4-ზე გაიხსნება მაშინაც, როცა მას მოგვიანებით rofi-დან გახსნი.

### Chrome-ის აპის ბრძანება და class

```bash
# ბრძანება — .desktop ფაილიდან
grep -l -i "^Name=Claude$" ~/.local/share/applications/*.desktop
grep -E "^(Exec|StartupWMClass)=" ~/.local/share/applications/chrome-*-Profile_12.desktop

# რეალური class — ფანჯარა გახსნილი უნდა იყოს
hyprctl clients | grep -E "class|workspace"
```

`.desktop`-ში წერია `StartupWMClass=crx_…` — ეს X11-ის class-ია. Wayland-ზე Chrome იძლევა `chrome-<app-id>-<Profile>`-ს. **წესში ყოველთვის `hyprctl clients`-ის მნიშვნელობა.**

---

## 3. გამოცდა გადატვირთვის გარეშე

```bash
# წესი დროებით
hyprctl eval 'hl.window_rule({ name = "t", match = { class = "^chrome-fmpnliohjhemenmnlpbfagaolkdacoja-.*$" }, workspace = "4 silent" })'

# აპის გახსნა და შედეგი
google-chrome-stable '--profile-directory=Profile 12' --app-id=fmpnliohjhemenmnlpbfagaolkdacoja &
hyprctl clients | grep -E "class|workspace"
```

autostart-ის სრული შემოწმება — მხოლოდ ხელახალი შესვლით (logout/login ან reboot).

---

## 4. Pitfalls

| შეცდომა | რატომ ხდება | სწორი გზა |
|---|---|---|
| Chrome-ის აპი `exec_cmd(…, { workspace = "4" })`-ით და მიმდინარე workspace-ზე იხსნება | Chrome ფანჯარას არსებულ პროცესს გადასცემს — PID არ ემთხვევა | window rule class-ით |
| window rule `class = "^crx_…$"` და არ მუშაობს | `crx_…` X11-ისაა (`StartupWMClass`); Wayland-ზე class `chrome-<app-id>-<Profile>`-ია | `hyprctl clients`-ით ნანახი class |
| `alacritty -e claude` — `claude`-დან გასვლისას ფანჯარა ქრება | ტერმინალი ცოცხლობს მანამ, სანამ მისი პროცესი | `zsh -ic 'claude; exec zsh'` |
| rebuild-ის შემდეგ ახალი autostart არ გაეშვა | `hyprland.start` მხოლოდ სესიის დაწყებისას სრულდება | logout/login ან reboot |
| nm-applet-ის დამატება აქაც | systemd service უკვე უშვებს — ორი applet, ორი ხატულა | nm-applet მხოლოდ `programs.nm-applet` |
| Nix-ის `''…''` სტრიქონში Lua-ს `''` | Nix-ში `''` სტრიქონის დასასრულია → evaluation error | Lua-ში ორი ერთმაგი ბრჭყალი ერთად არ დაწერო; საჭიროების შემთხვევაში `'''` (Nix-ის escape) |
