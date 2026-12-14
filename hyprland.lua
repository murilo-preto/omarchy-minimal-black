-- Minimal Black theme Hyprland overrides.
-- Loaded only while minimal-black is the active theme.
--
-- NOTE: Omarchy refuses to stage *.lua from a theme installed via
-- `omarchy theme install` (it would be running a stranger's code). This file
-- takes effect only when the theme directory is one you wrote yourself or a
-- symlink to your own working copy. See README.
--
-- Transparency follows Omarchy's own switch, Appearance > Windows > Window
-- Opacity (or `omarchy hyprland window transparency <mode>`):
--   opaque      - solid windows; the theme adds no opacity of its own.
--   transparent - the theme's look: every window a little see-through,
--                 terminals a bit more, blurred behind.
--   glassy      - Omarchy's glassy toggle (loaded after this file) does it all.
-- Switching reloads Hyprland, which re-reads this file.

local toggles_dir = (os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state"))
  .. "/omarchy/toggles/hypr/"

local function toggle_on(name)
  local file = io.open(toggles_dir .. name .. ".lua", "r")
  if file then
    file:close()
    return true
  end
  return false
end

local mode = "transparent"
if toggle_on("window-opaque") then
  mode = "opaque"
elseif toggle_on("window-glassy") then
  mode = "glassy"
end

-- Hairline translucent edges, like macOS window chrome.
local active_border_color = "rgba(e7e9ea33)"
local inactive_border_color = "rgba(e7e9ea14)"

hl.config({
  general = {
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },

    border_size = 1,

    -- Edge-to-edge: no gaps between windows, no borders.
    -- Uncomment for the full minimal look.
    -- gaps_in = 0,
    -- gaps_out = 0,
    -- border_size = 0,
  },

  group = {
    col = {
      border_active = active_border_color,
      border_inactive = inactive_border_color,
    },
  },

  decoration = {
    rounding = 14,

    -- Soft drop shadow so panes float above the wallpaper.
    shadow = {
      enabled = true,
      range = 24,
      render_power = 3,
      color = "rgba(00000066)",
    },

    -- Only visible behind something see-through. Glassy mode swaps in
    -- Omarchy's own blur, since its toggle loads after this file.
    blur = {
      enabled = true,
      size = 8,
      passes = 3,
      contrast = 1.02,
      brightness = 1.00,
      vibrancy = 0.20,
      vibrancy_darkness = 0.15,
      noise = 0.02,
      ignore_opacity = true,
      new_optimizations = true,
    },
  },
})

if mode == "transparent" then
  -- Global window opacity (as in amekoji), so every window -- browsers
  -- included -- is a little transparent. Multiplies with window rules.
  hl.config({
    decoration = {
      active_opacity = 0.90,
      inactive_opacity = 0.88,
      fullscreen_opacity = 1.0,
    },
  })

  -- Terminals and the other windows Omarchy makes transparent get a little
  -- more, overriding Omarchy's default "0.985 0.96". Apps that opt out
  -- (steam, qemu, video web apps, picture-in-picture) get only the global
  -- opacity above.
  o.window({ tag = "transparent-window" }, { opacity = "0.94 0.90" })
end

-- Glass for shell surfaces (see shell.toml): blur behind menus, notifications,
-- OSD and popups. The bar is left to Appearance > Top Bar > Background, whose
-- Glassy option adds its own blur. ignore_alpha sits between the scrims
-- (<= 0.30) and the cards (>= 0.55), so only the cards get blurred, not the
-- full-screen dim layer behind a menu.
hl.layer_rule({
  match = { namespace = "^omarchy-(menu|clipboard|emojis|keyboard-panel|notifications|osd|polkit|reminders|network-qr)$" },
  blur = true,
  blur_popups = true,
  ignore_alpha = 0.4,
})
