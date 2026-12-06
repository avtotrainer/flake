# ქსელი — NetworkManager, nm-applet, MES (enterprise Wi-Fi)

ქსელს მართავს NetworkManager. ზედა ბარში ქსელის საკუთარი ნიშნული **არ არის** — ამას აკეთებს nm-applet waybar-ის `tray`-ში.

---

## 1. გადაწყვეტილების კლასიფიკაცია

| რა | ფენა | ფაილი |
|---|---|---|
| NetworkManager | System | `hosts/<host>/default.nix` (`networking.networkmanager.enable`) |
| nm-applet (tray ხატულა + `nm-connection-editor`) | System (desktop) | `modules/nixos/hyprland.nix` → `programs.nm-applet.enable` |
| tray ბარში | User | `home/waybar/waybar.nix` → `"tray"` მოდული |
| MES პროფილი | System, host-specific | `hosts/{laptop,delltc}/wifi/mes.nix` |
| MES-ის პაროლი | repo-ს გარეთ | `/etc/nixos/secrets/mes.env` (root, 0600) |

### რატომ nm-applet და არა საკუთარი სკრიპტი

ადრე ბარში იყო `network` მოდული + `wifi-menu.sh` (rofi + nmcli). ის მხოლოდ PSK/ღია ქსელებს ფარავდა; enterprise (EAP) ქსელს, როგორიცაა MES, ვერ უერთდებოდა. nm-applet ყველაფერს ფარავს (VPN-ის, EAP-ის, ხელით რედაქტირების ჩათვლით), ამიტომ სკრიპტი და `network` მოდული ამოღებულია.

### რატომ `programs.nm-applet` და არა `exec_cmd("nm-applet")`

`programs.nm-applet.enable` ქმნის systemd **user service**-ს, რომელიც `graphical-session.target`-ზეა მიბმული. Hyprland აქ UWSM-ით ეშვება (`withUWSM = true`), ამიტომ ეს target არსებობს და applet თავისით იწყება. Hyprland-ის autostart-ში მეორედ გაშვება არ სჭირდება.

---

## 2. MES — `ensureProfiles` + საიდუმლო ფაილი

```nix
networking.networkmanager.ensureProfiles = {
  environmentFiles = [ "/etc/nixos/secrets/mes.env" ];
  profiles.MES = {
    connection = { id = "MES"; type = "wifi"; autoconnect = true; };
    wifi = { ssid = "MES"; mode = "infrastructure"; };
    wifi-security.key-mgmt = "wpa-eap";
    "802-1x" = {
      eap = "peap";
      identity = "…";
      password = "$MES_PASS";      # ჩაისმება activation-ისას envsubst-ით
      phase2-auth = "mschapv2";
    };
    ipv4.method = "auto";
    ipv6.method = "auto";
  };
};
```

საიდუმლო ფაილი იქმნება **ხელით**, ერთხელ, თითოეულ host-ზე, rebuild-მდე:

```bash
sudo install -d -m 700 /etc/nixos/secrets
sudo install -m 600 /dev/null /etc/nixos/secrets/mes.env
sudoedit /etc/nixos/secrets/mes.env      # შიგთავსი: MES_PASS='პაროლი'
```

> `/etc/nixos` ამ მანქანაზე symlink-ია `~/Flake`-ზე, ანუ ფაილი ფიზიკურად `~/Flake/secrets/`-შია. ამიტომ `.gitignore`-ში არის `secrets/`. flake git-tracked ფაილებს კითხულობს, ამიტომ store-შიც არ ხვდება.

`ensureProfiles`-ით შექმნილი პროფილი ცხოვრობს `/run/NetworkManager/system-connections/`-ში და ყოველ boot/rebuild-ზე თავიდან იწერება — ხელით ცვლილება იქ არ ინახება.

### მნიშვნელოვანი: `mes` ≠ `MES`

ეს ორი **სხვადასხვა** ქსელია, სხვადასხვა აუთენტიფიკაციით:

| SSID | აუთენტიფიკაცია |
|---|---|
| `MES` | EAP (PEAP/MSCHAPv2) — დეკლარატიული, `mes.nix` |
| `mes` | PSK (პაროლი) — ხელით შენახული NetworkManager-ში |

---

## 3. შემოწმება

```bash
systemctl status NetworkManager-ensure-profiles.service --no-pager
nmcli -f NAME,UUID,FILENAME con show | grep -i mes      # MES → /run/NetworkManager/...
nmcli con up id MES                                       # MES-ის ზონაში
systemctl --user status nm-applet.service --no-pager
```

ძველი/გამოუყენებელი პროფილები:

```bash
nmcli -f NAME,UUID,TIMESTAMP-REAL con show               # "never" = არასოდეს გამოყენებულა
nmcli con delete uuid <UUID>                             # სახელით არა: სახელები მეორდება
```

---

## 4. Pitfalls

| შეცდომა | რატომ ხდება | სწორი გზა |
|---|---|---|
| keyfile-ში `password=@/run/secrets/…` | NetworkManager `@`-ს ფაილის მისამართად **არ** კითხულობს — პაროლი სიტყვასიტყვით `@/run/…` ხდება | `ensureProfiles` + `environmentFiles` + `$VAR` |
| `NetworkManager-ensure-profiles.service: Failed to load environment files` | `mes.env` არ არსებობს (ახალ host-ზე ან rebuild საიდუმლოს შექმნამდე) | ჯერ ფაილი, მერე `sudo systemctl restart NetworkManager-ensure-profiles.service` |
| პაროლი პირდაპირ `.nix` ფაილში | ხვდება git-ში და world-readable `/nix/store`-ში | მხოლოდ `$VAR`, მნიშვნელობა — `/etc/nixos/secrets/` |
| `git add -A` და `secrets/` repo-ში | `/etc/nixos` → `~/Flake` | `secrets/` `.gitignore`-შია; დირექტორია root-ის, 0700 |
| `nmcli con delete MES` | რამდენიმე პროფილს ერთი სახელი აქვს | წაშლა მხოლოდ `uuid`-ით |
| `mes`-ისა და `MES`-ის "დუბლიკატად" წაშლა | ერთი SSID არ არის — სხვადასხვა ქსელი და აუთენტიფიკაცია | შეადარე `802-11-wireless.ssid` და `key-mgmt` (`nmcli -g … con show uuid …`) |
| nm-applet-ის ხატულა არ ჩანს | ბარში არ არის `tray` მოდული, ან service ჯერ არ დაწყებულა (ახალი unit — შემდეგ login-მდე) | `"tray"` waybar-ში; `systemctl --user start nm-applet.service` |
| tray-ში `exec_cmd("nm-applet")` + `programs.nm-applet` ერთად | ორი applet, ორი ხატულა | მხოლოდ `programs.nm-applet.enable` |
