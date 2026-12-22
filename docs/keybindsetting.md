-- ImL Shell / Hyprland 0.57 standalone keybindings
-- Use instead of the previous keybind block/module, not alongside it.
-- Key choices formerly stored in variables.lua are VM defaults.
-- No Caelestia, host paths, custom utility modules or automatic session actions.
local iml = "env IML_SHELL_DIR=/usr/share/iml-shell iml-ctl "
local locked = { locked = true }
local repeat_key = { repeating = true }
local locked_repeat = { locked = true, repeating = true }
local mouse = { mouse = true }

local function bind(key, dispatcher, flags)
hl.bind(key, dispatcher, flags or {})
end

local function run(key, cmd, flags)
bind(key, hl.dsp.exec_cmd(cmd), flags)
end

local function shell(key, action, flags)
run(key, iml .. action, flags)
end

-- Applications (fallbacks selected by the guest shell)
run("SUPER + Q", "for t in kitty foot alacritty konsole xterm; do command -v \"$t\" >/dev/null 2>&1 && exec \"$t\"; done")
run("SUPER + E", "thunar")
run("SUPER + B", "firefox")
run("SUPER + ALT + E", "if command -v code >/dev/null 2>&1; then exec code; elif command -v mousepad >/dev/null 2>&1; then exec mousepad; fi")
run("SUPER + ALT + A", "pavucontrol")

-- Workspaces 1..10
for i = 1, 10 do
local key = tostring(i % 10)
local ws = tostring(i)
bind("SUPER + " .. key, hl.dsp.focus({ workspace = ws }))
bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = ws }))
end
bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "+1" }))
bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "-1" }))
bind("SUPER + CTRL + RIGHT", hl.dsp.focus({ workspace = "+1" }), repeat_key)
bind("SUPER + CTRL + LEFT", hl.dsp.focus({ workspace = "-1" }), repeat_key)
bind("SUPER + CTRL + SHIFT + RIGHT", hl.dsp.window.move({ workspace = "+1" }), repeat_key)
bind("SUPER + CTRL + SHIFT + LEFT", hl.dsp.window.move({ workspace = "-1" }), repeat_key)

-- Window management
for \_, dir in ipairs({ "left", "right", "up", "down" }) do
bind("SUPER + " .. dir, hl.dsp.focus({ direction = dir }))
bind("SUPER + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end
bind("SUPER + mouse:272", hl.dsp.window.drag(), mouse)
bind("SUPER + mouse:273", hl.dsp.window.resize(), mouse)
bind("SUPER + C", hl.dsp.window.close())
bind("SUPER + V", hl.dsp.window.float())
bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("SUPER + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind("SUPER + CTRL + C", hl.dsp.window.center())
bind("SUPER + CTRL + P", hl.dsp.window.pin())
bind("ALT + TAB", hl.dsp.window.cycle_next())
bind("ALT + SHIFT + TAB", hl.dsp.window.cycle_next({ next = false }))
bind("SUPER + G", hl.dsp.group.toggle())
bind("SUPER + CTRL + TAB", hl.dsp.group.next())
bind("SUPER + CTRL + SHIFT + TAB", hl.dsp.group.prev())

-- Special workspaces: no automatic application launching
bind("SUPER + S", hl.dsp.workspace.toggle_special("special"))
bind("SUPER + SHIFT + S", hl.dsp.window.move({ workspace = "special:special" }))
bind("SUPER + ALT + S", hl.dsp.window.move({ workspace = "e+0" }))
bind("SUPER + ALT + M", hl.dsp.workspace.toggle_special("music"))
bind("SUPER + ALT + T", hl.dsp.workspace.toggle_special("sysmon"))
bind("SUPER + ALT + B", hl.dsp.workspace.toggle_special("communication"))
bind("SUPER + ALT + O", hl.dsp.workspace.toggle_special("todo"))

-- ImL panels / actions
shell("ALT + D", "dashboard toggle")
shell("SUPER + ALT + C", "control toggle")
shell("SUPER + ALT + W", "wallpaper toggle")
shell("SUPER + P", "shell cyclePower")
shell("SUPER + ALT + N", "shell clearNotifs", locked)
run("CTRL + SUPER + ALT + R", "env IML_SHELL_DIR=/usr/share/iml-shell iml-reload", { release = true })

-- Brightness: avoid conflict with SUPER + UP/DOWN window focus.
shell("SUPER + ALT + UP", "shell brightnessUp")
shell("SUPER + ALT + DOWN", "shell brightnessDown")
shell("XF86MonBrightnessUp", "shell brightnessUp", locked_repeat)
shell("XF86MonBrightnessDown", "shell brightnessDown", locked_repeat)

-- Media and volume: go through ImL for capability checks / OSD.
shell("XF86AudioPlay", "shell mediaToggle", locked)
shell("XF86AudioPause", "shell mediaToggle", locked)
shell("XF86AudioNext", "shell mediaNext", locked)
shell("XF86AudioPrev", "shell mediaPrevious", locked)
shell("XF86AudioStop", "shell mediaStop", locked)
shell("XF86AudioRaiseVolume", "shell volumeUp", locked_repeat)
shell("XF86AudioLowerVolume", "shell volumeDown", locked_repeat)
shell("XF86AudioMute", "shell volumeMute", locked)
run("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", locked)

-- Optional VM smoke test; requires notify-send (libnotify).
run("SUPER + ALT + F12", "notify-send -u low 'ImL test' 'Notification runtime check'")
