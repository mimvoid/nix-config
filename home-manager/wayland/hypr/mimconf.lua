local M = {}
local H = {}

---@class Config
---@field col { active_border: string, inactive_border: string, shadow: string }

---@param cfg Config
function M.setup(cfg)
  H.set_bindings()

  hl.config({
    xwayland = { force_zero_scaling = true },

    general = {
      layout = "scrolling",
      gaps_in = 4,
      gaps_out = { top = 4, right = 12, bottom = 12, left = 12 },
      border_size = 1,
      resize_on_border = true,
      ["col.active_border"] = cfg.col.active_border,
      ["col.inactive_border"] = cfg.col.inactive_border,
    },

    scrolling = { column_width = 0.6 },

    decoration = {
      rounding = 4,
      active_opacity = 0.9,
      inactive_opacity = 0.75,
      fullscreen_opacity = 1.0,

      shadow = {
        enabled = true,
        offset = { 2, 2 },
        range = 2,
        render_power = 1,
      },

      blur = {
        enabled = true,
        xray = true,
        size = 1,
        passes = 2,
        contrast = 1.2,
        noise = 0.02,
      },
    },

    ecosystem = {
      no_update_news = true,
      no_donation_nag = true,
    },

    misc = {
      force_default_wallpaper = 0,
      disable_hyprland_logo = true,
      disable_splash_rendering = true,
    },
  })

  H.set_window_rules()
  H.set_layer_rules()
  H.set_animations()
end

function H.set_animations()
  local beziers = {
    overshoot = { { 0.05, 0.9 }, { 0.1, 1.1 } },
    overshootMini = { { 0.1, 0.9 }, { 0.1, 1.02 } },
    easeInOutBack = { { 0.6, -0.1 }, { 0.3, 1.1 } },
  }
  for name, points in pairs(beziers) do
    hl.curve(name, { type = "bezier", points = points })
  end

  local animations = {
    windows = { speed = 3, bezier = "overshoot" },
    windowsOut = { speed = 2, style = "popin 80%" },
    layersIn = { speed = 5, bezier = "overshoot" },
    border = { speed = 3 },
    borderangle = { speed = 2 },
    fade = { speed = 2 },
    workspaces = { speed = 2, style = "fade" },
  }
  for leaf, props in pairs(animations) do
    hl.animation({
      leaf = leaf,
      enabled = true, 
      speed = props.speed,
      bezier = props.bezier or "default",
      style = props.style,
    })
  end
end

function H.set_window_rules()
  hl.window_rule({ match = { class = "tauonmb" }, workspace = 9 })

  local focused_opaque = { "firefox$", "FreeTube", "Godot", "org.godotengine.Editor", "zen" }
  hl.window_rule({
    match = { class = table.concat(focused_opaque, "|") },
    opacity = "1.0 override 0.85 override",
  })

  local opaque = { "digikam$", "Inkscape$", "krita$", "virt-manager" }
  hl.window_rule({
    match = { class = table.concat(opaque, "|") },
    opaque = true,
  })

  -- For some Krita plugin windows.
  hl.window_rule({
    match = { class = "krita$", float = true },
    border_size = 0,
    xray = false,
    no_initial_focus = true,
    no_blur = true,
    no_shadow = true,
  })
end

function H.set_layer_rules()
  hl.layer_rule({
    match = { namespace = "launcher" },
    blur = true,
    ignore_alpha = 1,
    no_anim = true,
    xray = false,
  })
end

function H.set_bindings()
  -- Resize windows with left mouse button
  hl.bind("SUPER + mouse:272", hl.dsp.window.resize(), { mouse = true })
  -- Move windows with right mouse button
  hl.bind("SUPER + mouse:273", hl.dsp.window.drag(), { mouse = true })

  hl.bind("SUPER + F", hl.dsp.window.fullscreen())
  hl.bind("SUPER + Q", hl.dsp.window.close())

  -- Workspaces
  for i = 1, 9 do
    hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
  end

  local vim_motions = {
    { key = "H", direction = "l", x = -10, y = 0 },
    { key = "L", direction = "r", x = 10, y = 0 },
    { key = "K", direction = "u", x = 0, y = -10 },
    { key = "J", direction = "d", x = 0, y = 10 },
  }
  for i = 1, #vim_motions do
    local dir = vim_motions[i]

    -- Switch focus
    hl.bind("SUPER + " .. dir.key, hl.dsp.focus({ direction = dir.direction }))

    -- Move window
    hl.bind("SUPER + SHIFT + " .. dir.key, hl.dsp.window.move({ direction = dir.direction }))

    -- Repeated resize
    hl.bind(
      "SUPER + ALT + " .. dir.key,
      hl.dsp.window.resize({ x = dir.x, y = dir.y, relative = true }),
      { repeating = true }
    )
  end

  -- Application bindings
  hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))
  hl.bind("SUPER + E", hl.dsp.exec_cmd("thunar"))
  hl.bind("SUPER + space", hl.dsp.exec_cmd("fuzzel"))
  hl.bind("SUPER + W", hl.dsp.exec_cmd("firefox"))
  hl.bind("SUPER + D", hl.dsp.exec_cmd("kitty dooit"))
  hl.bind("SUPER + M", hl.dsp.exec_cmd("tauon"))
  hl.bind("SUPER + A", hl.dsp.exec_cmd("krita"))
  hl.bind("SUPER + O", hl.dsp.exec_cmd("obsidian"))
  hl.bind("SUPER + N", hl.dsp.exec_cmd("networkmanager_dmenu"))

  hl.bind("SUPER + C", hl.dsp.exec_cmd("hyprpicker --autocopy --format=hex"))

  local hyprshot = {
    output = "Print",
    window = "SUPER + Print",
    region = "SUPER + SHIFT + Print",
  }
  for mode, keys in pairs(hyprshot) do
    hl.bind(keys, hl.dsp.exec_cmd("hyprshot -m " .. mode .. " --freeze -o ~/Pictures/Screenshots -f $(date +%F_%H-%M-%S).png"))
  end

  -- AGS
  hl.bind("SUPER + SHIFT + Q", hl.dsp.exec_cmd("ags toggle 'session'"))

  -- I use this binding to manually reload config changes.
  -- Having AGS reload also serves as a good visual indicator.
  -- You can replace it with any bar (e.g. waybar) you like.
  hl.bind("SUPER + R", hl.dsp.exec_cmd("hyprctl reload config-only ; ags quit && ags run"))
end

return M
