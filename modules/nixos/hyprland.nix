{ config, pkgs, lib, ... }:

{
  #############################################
  # X / DISPLAY MANAGER
  #############################################
  services.xserver.enable = true;

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  services.displayManager.defaultSession = "hyprland-uwsm";

  services.displayManager.autoLogin = {
    enable = true;
    user = "avto";
  };

  #############################################
  # HYPRLAND
  #############################################
  # nm-applet: tray ხატულა + nm-connection-editor (enterprise/EAP ქსელებისთვის).
  # systemd user service-ით ეშვება (graphical-session.target, UWSM), exec_cmd არ სჭირდება.
  programs.nm-applet.enable = true;

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  #############################################
  # CURSOR (SYSTEM-WIDE)
  #############################################
  environment.systemPackages = with pkgs; [
    bibata-cursors
  ];

  environment.sessionVariables = {
    XCURSOR_THEME = "Bibata-Modern-Ice";
    XCURSOR_SIZE = "24";
  };

  #############################################
  # HYPRLAND CONFIG (SYSTEM LAYER)
  # Hyprland >= 0.57: მხოლოდ Lua (hyprland.conf აღარ იკითხება)
  #############################################
  environment.etc."xdg/hypr/hyprland.lua".text = ''
-------------------------------------------------
-- HYPRLAND CONFIG — Lua (0.57+)
-- გადატანილია ძველი hyprland.conf-იდან 1:1
-------------------------------------------------

---- ENVIRONMENT ----
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("WLR_NO_HARDWARE_CURSORS", "1")
hl.env("LIBVA_DRIVER_NAME", "iHD")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("GDK_BACKEND", "wayland")

---- APPLICATION VARIABLES ----
local terminal    = "alacritty"
local browser     = "google-chrome-stable"
local fileManager = "thunar"
local menu        = "rofi -show drun"
local claudeApp   = "google-chrome-stable '--profile-directory=Profile 12' --app-id=fmpnliohjhemenmnlpbfagaolkdacoja"

---- MONITOR ----
hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto",
    scale    = "1",
})

---- OPTIONS ----
hl.config({
    input = {
        kb_layout  = "us,ge-custom",
        kb_variant = ",",
        kb_options = "grp:win_space_toggle",

        follow_mouse = 1,
        repeat_delay = 300,
        repeat_rate  = 35,

        touchpad = {
            natural_scroll   = true,
            tap_to_click     = true,
            scroll_factor    = 0.8,
        },
    },

    general = {
        gaps_in     = 4,
        gaps_out    = 2,
        border_size = 2,
        allow_tearing           = true,
        extend_border_grab_area = 0,
        hover_icon_on_border    = true,
    },

    decoration = {
        rounding         = 8,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
        force_split    = 2,
    },
})

---- ANIMATIONS ----
hl.animation({ leaf = "windows",   enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "fade",      enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "global",    enabled = true, speed = 7, bezier = "default" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 6, bezier = "default", style = "popin" })
hl.animation({ leaf = "fadeIn",    enabled = true, speed = 6, bezier = "default" })
hl.animation({ leaf = "fadeOut",   enabled = true, speed = 6, bezier = "default" })

---- BINDS ----
local mod = "SUPER"

hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + B",      hl.dsp.exec_cmd(browser))
hl.bind(mod .. " + F",      hl.dsp.exec_cmd(fileManager))
hl.bind(mod .. " + R",      hl.dsp.exec_cmd(menu))

hl.bind(mod .. " + C",         hl.dsp.window.close())
hl.bind(mod .. " + V",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + SHIFT + Q", hl.dsp.exec_cmd("uwsm stop"))

hl.bind(mod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + J", hl.dsp.focus({ direction = "down" }))

---- WORKSPACES ----
for i = 1, 10 do
    local key = i % 10 -- 10 -> კლავიში 0
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

---- WINDOW RULES ----
-- blueman: Devices / Local Services ჩვეულებრივი ფანჯრებია და tile-დება (ეკრანის ნახევარი).
-- Adapters დიალოგია და თავისით float-დება — ესენიც იმავე სტილში: მცურავი, ცენტრში.
hl.window_rule({
    name   = "blueman-float",
    match  = { class = "^(blueman-manager|blueman-services)$" },
    float  = true,
    center = true,
    size   = "640 460",
})

-- Claude (Chrome-ის აპი) ყოველთვის workspace 4-ზე
hl.window_rule({
    name      = "claude-app-ws4",
    match     = { class = "^chrome-fmpnliohjhemenmnlpbfagaolkdacoja-.*$" },
    workspace = "4 silent",
})

-- mako (namespace "notifications"): შეტყობინებები ზემოდან ჩამოიშლება, ფარდასავით
hl.layer_rule({
    name      = "notifications-slide",
    match     = { namespace = "^notifications$" },
    animation = "slide top",
})

---- RESIZE MODE ----
hl.bind(mod .. " + SHIFT + R", hl.dsp.submap("resize"))

hl.define_submap("resize", function()
    hl.bind("left",   hl.dsp.window.resize({ x = -20, y = 0,   relative = true }))
    hl.bind("right",  hl.dsp.window.resize({ x = 20,  y = 0,   relative = true }))
    hl.bind("up",     hl.dsp.window.resize({ x = 0,   y = -20, relative = true }))
    hl.bind("down",   hl.dsp.window.resize({ x = 0,   y = 20,  relative = true }))
    hl.bind("escape", hl.dsp.submap("reset"))
end)

---- AUTOSTART ----
hl.on("hyprland.start", function()
    -- blueman-applet აქ არ ეშვება: services.blueman-ის XDG autostart-ს UWSM უშვებს
    -- (app-blueman@autostart.service). აქაც რომ ეწეროს, ორჯერ გაეშვება.
    hl.exec_cmd("systemctl --user restart wireplumber")

    hl.exec_cmd(terminal, { workspace = "2 silent" })
    hl.exec_cmd(browser,  { workspace = "1" })

    -- 3: Claude Code ტერმინალში (~/Flake). claude-დან გასვლის შემდეგ shell რჩება.
    hl.exec_cmd(terminal .. " --working-directory ~/Flake -e zsh -ic 'claude; exec zsh'", { workspace = "3 silent" })

    -- 4: Claude (Chrome-ის აპი, rofi-ში "Claude"). workspace-ს window rule ანიჭებს (იხ. WINDOW RULES):
    -- Chrome ახალ ფანჯარას უკვე გაშვებულ პროცესს გადასცემს, ამიტომ exec_cmd-ის { workspace } აქ არ მუშაობს.
    hl.exec_cmd(claudeApp)
end)
'';
}
