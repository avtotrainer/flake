# Neovim (NvChad) NixOS flake-ში

NvChad ბუნებით **არადეკლარატიულია**: lazy.nvim პლაგინებს გაშვებისას ჩამოტვირთავს და `lazy-lock.json`-ს კონფიგის საქაღალდეში წერს, base46 ფერების ქეშს თავად აწყობს. ამიტომ მთლიანად Nix-ში ვერ ჩაიდება — საჭიროა მკაფიო ზღვარი.

---

## 1. ვინ რას მართავს

| რა | ვინ | სად |
|---|---|---|
| nvim, LSP-ები, formatter-ები, linter-ები, ripgrep/fd | **Nix** (User Layer) | `home/nvim/nvim.nix` |
| NvChad კონფიგი | **git** | `avtotrainer/nvchad-2.5-config`, ბრენჩი `windows` (Linux + Windows საერთო) → `~/Projects/nvchad-2.5-config` |
| პლაგინების ვერსიები | **`lazy-lock.json`** git-ში | იგივე რეპო; ახალ მანქანაზე `:Lazy restore` |
| ფერების თემა | `chadrc.lua` → `M.base46` | სისტემის პალიტრა (`home/alacritty/alacritty.nix`), იხ. `docs/desktop/theming.md` |

Copilot (`copilot.lua`): language server Nix-იდანაა (`copilot-language-server`, unfree) — `lua/plugins/copilot.lua` NixOS-ზე მას PATH-ში პოულობს. პირველ გაშვებაზე `:Copilot auth`.

Mason Linux-ზე არ გამოიყენება — ხელსაწყოები Nix-იდანაა (`chadrc.lua`-ში `M.mason` მხოლოდ `has("win32")`-ზე ირთვება).

---

## 2. მიბმა — `home/nvim/nvim.nix`

```nix
programs.neovim.sideloadInitLua = true;   # HM-ის init.lua ~/.config/nvim-ში აღარ იწერება

xdg.configFile."nvim".source =
  if devMode
  then config.lib.file.mkOutOfStoreSymlink nvchadDevPath   # ~/.config/nvim → ~/Projects/nvchad-2.5-config
  else nvchadPinned;
```

- `mkOutOfStoreSymlink` — symlink პირდაპირ dev რეპოზე, store-ის გავლით არა: კონფიგი ჩაწერადია, ცვლილება rebuild-ის გარეშე ჩანს.
- `sideloadInitLua` — HM provider-ების (`node`/`python3`/`ruby`) init-ს wrapper-ის `--cmd`-ით ტვირთავს, ამიტომ `~/.config/nvim/init.lua` NvChad-ისაა.
- host-ზე, სადაც `~/Projects/nvchad-2.5-config` არ არის (delltc, wsl), symlink ცარიელ ადგილზე მიუთითებს — nvim NvChad-ის გარეშე იხსნება. იქ ჯერ `git clone -b windows …`.

---

## 3. ახალ მანქანაზე / განახლება

```bash
git clone -b windows git@github.com:avtotrainer/nvchad-2.5-config.git ~/Projects/nvchad-2.5-config
sudo nixos-rebuild switch --flake .#laptop
nvim                       # პირველ გაშვებაზე lazy პლაგინებს აყენებს
:Lazy restore              # ვერსიები ზუსტად lazy-lock.json-იდან
```

თემის/`chadrc.lua`-ის შეცვლის შემდეგ base46 ქეში თავიდან უნდა აიწყოს:

```bash
rm -rf ~/.local/share/nvim/nvchad/base46     # შემდეგ გაშვებაზე თავიდან აიწყობა
```

---

## 4. Pitfalls

| შეცდომა | რატომ ხდება | სწორი გზა |
|---|---|---|
| `xdg.configFile."nvim"` + `recursive = true` dev რეპოზე | HM თითოეულ ფაილს ცალკე symlink-ად აკეთებს და dev რეპოს ფაილებს store-ის symlink-ებით ანაცვლებს (ორიგინალები `.bak`-ად) | `mkOutOfStoreSymlink` მთელ დირექტორიაზე, `recursive`-ის გარეშე |
| კონფიგი `/nix/store`-იდან (`fetchgit`) | read-only — lazy ვერ წერს `lazy-lock.json`-ს | dev რეპო `mkOutOfStoreSymlink`-ით |
| `~/.config/nvim/init.lua` "is in the way" / NvChad არ იტვირთება | `programs.neovim` (provider-ები) თავის `init.lua`-ს წერს | `programs.neovim.sideloadInitLua = true` |
| `M.ui.theme = "…"` არ მოქმედებს | NvChad v2.5-ში `theme`/`transparency`/`hl_override` გადავიდა `M.base46`-ში; `M.ui.theme` ჩუმად იგნორირდება | `M.base46 = { theme = …, transparency = …, hl_override = … }` |
| თემა შეიცვალა, ფერები ძველია | base46 ქეში (`~/.local/share/nvim/nvchad/base46`) ძველია | ქეშის წაშლა ან nvim-ში `:lua require("base46").load_all_highlights()` |
| Copilot NixOS-ზე: server არ ეშვება | copilot.lua-ს ჩამოტვირთული native binary NixOS-ზე ვერ ეშვება (dynamic linker) | `copilot-language-server` `home.packages`-ში |
| `tree-sitter CLI not found` | nvim-treesitter-ის main ბრენჩი parser-ებს `tree-sitter build`-ით აწყობს (ძველი master თავად აწყობდა) | `tree-sitter` + `gcc` `home.packages`-ში |
| Mason Linux-ზე | NixOS-ზე Mason-ის binary-ები ხშირად არ ეშვება (dynamic linker) | ხელსაწყოები `home.packages`-ში |
