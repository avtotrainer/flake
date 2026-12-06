# Bluetooth tray — blueman overlay (მარცხენა კლიკი → მენიუ, Escape)

blueman-applet tray-შია (waybar `tray`). ორი upstream ქცევა შეცვლილია overlay-ით, ერთი — Hyprland-ის window rule-ით.

---

## 1. რა შეიცვალა და სად

| ქცევა | upstream | ჩვენთან | ფაილი |
|---|---|---|---|
| tray ხატულაზე მარცხენა კლიკი | ხსნის blueman-manager-ს (აპლიკაცია) | ხსნის მენიუს (როგორც nm-applet) | `modules/nixos/overlays.nix` |
| Devices (`blueman-manager`) Escape | არ იხურება (მხოლოდ `Ctrl+Q`/`Ctrl+W`) | იხურება | `modules/nixos/overlays.nix` |
| Devices / Local Services ფანჯარა | tile-დება (ეკრანის ნახევარი) | მცურავი, ცენტრში, 640×460 — როგორც Adapters | `modules/nixos/hyprland.nix` |

Adapters (`blueman-adapters`) დიალოგია — თავისით float-დება და Escape-ით იხურება. Local Services-ს (`blueman-services`) Escape upstream-შივე აქვს.

---

## 2. overlay

```nix
(final: prev: {
  blueman = prev.blueman.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace blueman/main/indicators/StatusNotifierItem.py \
        --replace-fail "ItemIsMenu = False" "ItemIsMenu = True"

      substituteInPlace blueman/main/Manager.py \
        --replace-fail '["<Ctrl>q", "<Ctrl>w"]' '["<Ctrl>q", "<Ctrl>w", "Escape"]'
    '';
  });
})
```

### რატომ მუშაობს

- **`ItemIsMenu`** — StatusNotifierItem-ის თვისება. `True` → tray host (waybar) მარცხენა კლიკზე მენიუს აჩვენებს; `False` → `Activate()`-ს იძახებს, blueman კი ამაზე manager-ს ხსნის. nm-applet-ს `True` აქვს.
- **Escape** — `Gtk.Application.set_accels_for_action("app.Quit", …)`-ს ემატება `"Escape"`, ზუსტად ისე, როგორც `blueman-services`-ს upstream-ში აქვს.

### რატომ overlay და არა სხვა რამ

- blueman-ს ამის პარამეტრი არ აქვს (gsettings-ში არ არის).
- waybar-ის `tray`-ს მარცხენა/მარჯვენა კლიკის გადაცვლის ოფცია არ აქვს.
- Hyprland-ში გლობალური Escape bind ყველა აპს წაართმევდა Escape-ს.
- overlay System Layer-შია, რადგან `useGlobalPkgs = true` (იხ. `docs/tools/claude-code.md`).

`--replace-fail` → თუ blueman-ის ახალ ვერსიაში ტექსტი შეიცვალა, build **ჩავარდება** და არა ჩუმად გაუქმდება patch.

---

## 3. შემოწმება

```bash
# patch მოხვდა თუ არა (rebuild-მდე)
p=$(nix build --no-link --print-out-paths .#nixosConfigurations.laptop.pkgs.blueman)
grep -n "ItemIsMenu =" $p/lib/python*/site-packages/blueman/main/indicators/StatusNotifierItem.py
grep -n "set_accels_for_action" $p/lib/python*/site-packages/blueman/main/Manager.py

# rebuild-ის შემდეგ — applet თავიდან
pkill blueman-applet; blueman-applet >/dev/null 2>&1 & disown

# ფანჯრის class და float მდგომარეობა
hyprctl clients | grep -A6 blueman
```

---

## 4. Pitfalls

| შეცდომა | რატომ ხდება | სწორი გზა |
|---|---|---|
| rebuild-ის შემდეგ მარცხენა კლიკი ისევ აპს ხსნის | ძველი `blueman-applet` პროცესი ჯერ ცოცხალია | applet-ის გადატვირთვა ან re-login |
| Escape არ მუშაობს ღია Devices ფანჯარაში | ფანჯარა ძველი binary-დანაა | დახურე და თავიდან გახსენი |
| build ჩავარდა `substituteInPlace … pattern doesn't match` | blueman-ის განახლებამ შეცვალა კოდი | ახალი წყაროს ნახვა (`nix build …pkgs.blueman.src`), pattern-ის განახლება |
| overlay `home/`-ში | `useGlobalPkgs = true` → HM-ის overlay იგნორირდება | მხოლოდ `modules/nixos/overlays.nix` |
| window rule `class = "blueman"` | class არის `blueman-manager` / `blueman-services` / `blueman-adapters` | `hyprctl clients`-ით გადამოწმება |
