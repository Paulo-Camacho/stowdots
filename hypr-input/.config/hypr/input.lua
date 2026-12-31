-- Personal input overrides. Loaded after Omarchy's defaults.
-- See https://wiki.hypr.land/Configuring/Basics/Variables/#input
-- this is the best i have gotten the framework13's trackpad to feel on any linux desktop manager. MACBOOK HERE I COME!!

hl.config({
  input = {
    kb_options = "ctrl:nocaps",

    -- Mice: no acceleration, stock speed. Per-mouse tweaks are further down.
    sensitivity = 0,
    accel_profile = "flat",

    touchpad = {
      natural_scroll = true,
      clickfinger_behavior = true,
      -- The default touchpad scroll speed. Every window without a rule in
      -- touchpad_scroll below uses this.
      scroll_factor = 0.25,
    },
  },
})

-- Apps that need a different touchpad scroll speed than the default, because
-- their toolkit turns the same swipe into more or less movement. A rule
-- replaces the default (it does not multiply it). Classes must match in full.
-- Rules apply in this order; if two match a window, the later one wins.
-- Brave is the reference for Chromium/Electron apps and browser-installed apps.
-- Other toolkits keep their existing calibrated values below.
local brave_scroll = 0.10
local qt_quick_scroll = 2.80
local qt_widgets_scroll = 0.40
local dolphin_scroll = 0.19
local touchpad_scroll = {
  -- Chromium/Electron: scrolls far per unit, so slow it down.
  { "(brave-browser|chromium|[Cc]hromium-browser|[Gg]oogle-chrome.*|(brave|chrome|chromium)-.*)", brave_scroll },
  { "(chatgpt|com\\.anthropic\\.Claude|[Cc]laude)", brave_scroll },
  { "([Dd]iscord.*|com\\.discordapp\\.Discord|[Vv]esktop|dev\\.vencord\\.Vesktop)", brave_scroll },
  { "(obsidian|md\\.obsidian\\.Obsidian)", brave_scroll },
  { "spotify", 0.15 },
  { "org.gnome.Evince", 0.20 },
  { "com.github.xournalpp.xournalpp", 0.20 },
  { "(Code|code|code-oss|com.microsoft.VSCode|codium|VSCodium)", 0.41 },
  { "firefox", 0.70 },
  -- GTK4 and Zed scroll less per unit, so speed them up.
  { "org.gnome.Nautilus", 0.45 },
  { "dev.zed.Zed", 0.55 },
  { "(cantad|dashboard|fantasi|folio|folio-chooser|omawrite|signed)", qt_quick_scroll },
  { "org\\.kde\\.dolphin", dolphin_scroll },
  { "(.*\\.)?(qBittorrent|qbittorrent|strawberry|ark|assistant|designer|linguist|cmake-gui)", qt_widgets_scroll },
  { "(com\\.obsproject\\.Studio|obs)", qt_widgets_scroll },
  -- Terminals scroll in whole lines.
  { "(Alacritty|kitty|foot)", 0.80 },
  { "so\\.stencil\\.tern", 1 },
}

for _, rule in ipairs(touchpad_scroll) do
  o.window(rule[1], { scroll_touchpad = rule[2] })
end

o.window("chatgpt", { scroll_mouse = 0.9 })

-- Swipe between workspaces with three fingers.
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- Laptop touchpad: slightly faster pointer, with acceleration.
hl.device({
  name = "pixa3854:00-093a:0274-touchpad",
  sensitivity = 0.3,
  accel_profile = "adaptive",
})

hl.device({
  name = "r1mouse1-mouse",
  sensitivity = 0.01,
  scroll_factor = 1.8,
})

hl.device({
  name = "x8se-mouse",
  sensitivity = -0.2,
})

-- Logitech G305 X SL: slower pointer.
hl.device({
  name = "g305-x-sl-mouse",
  sensitivity = -0.3,
})
