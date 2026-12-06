{ ... }:


{
programs.alacritty = {
enable = true;


settings = {
general.live_config_reload = true;


env.COLORTERM = "truecolor";


window = {
opacity = 0.8;
padding = { x = 4; y = 4; };   # ტექსტი ჩარჩოს რომ არ ეკვროდეს
dynamic_title = true;
};


font = {
size = 14.25;
normal = { family = "Hack Nerd Font Mono"; style = "Regular"; };
bold = { family = "Hack Nerd Font Mono"; style = "Bold"; };
italic = { family = "Hack Nerd Font Mono"; style = "Italic"; };
bold_italic = { family = "Hack Nerd Font Mono"; style = "Bold Italic"; };
};


cursor = {
style = { shape = "Block"; blinking = "On"; };
blink_interval = 750;
};


scrolling = { history = 10000; multiplier = 3; };


selection.save_to_clipboard = true;


keyboard.bindings = [
{ key = "C"; mods = "Control|Shift"; action = "Copy"; }
{ key = "V"; mods = "Control|Shift"; action = "Paste"; }
{ key = "Q"; mods = "Control|Shift"; action = "Quit"; }
{ key = "Return"; mods = "Alt"; action = "SpawnNewInstance"; }
];


# NvChad base46 "gruvbox" (base_16). ANSI განაწილება = base46/term.lua
# (nvim-ის :terminal და alacritty ერთნაირად გამოიყურება).
colors = {
primary = { background = "#282828"; foreground = "#d5c4a1"; };   # base00 / base05
cursor = { text = "#282828"; cursor = "#d5c4a1"; };
selection = { text = "CellForeground"; background = "#423e3c"; }; # base02


normal = {
black = "#3c3836"; red = "#fb4934"; green = "#b8bb26";
yellow = "#fabd2f"; blue = "#83a598"; magenta = "#d3869b";
cyan = "#8ec07c"; white = "#d5c4a1";
};


bright = {
black = "#928374"; red = "#fb4934"; green = "#b8bb26";   # black: base46-ის #484442 ზედმეტად ჩამქრალია → gruvbox gray
yellow = "#fabd2f"; blue = "#83a598"; magenta = "#d3869b";
cyan = "#8ec07c"; white = "#fbf1c7";
};
};
};
};
}


