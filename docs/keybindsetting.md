-- ==================== ImL Shell ====================
local iml_ipc = [[bash "${XDG_CONFIG_HOME:-$HOME/.config}/iml-shell/scripts/iml-ctl"]]

-- Giữ nguyên SUPER + D để mở Dashboard song song với Caelestia
create_bind("SUPER + D", hl.dsp.exec_cmd(iml_ipc .. " dashboard toggle"))

-- Chuyển nhanh Power Profile (Saver -> Balanced -> Performance)
create_bind("SUPER + P", hl.dsp.exec_cmd(iml_ipc .. " shell cyclePower"))

-- Xóa nhanh toàn bộ thông báo của ImL Shell
create_bind("SUPER + ALT + N", hl.dsp.exec_cmd(iml_ipc .. " shell clearNotifs"), locked)

-- Tăng độ sáng 5%
create_bind("SUPER + UP", hl.dsp.exec_cmd(iml_ipc .. " shell brightnessUp"))

-- Giảm độ sáng 5%
create_bind("SUPER + DOWN", hl.dsp.exec_cmd(iml_ipc .. " shell brightnessDown"))

-- Mở / đóng Wallpaper Selector
create_bind("SUPER + ALT + W", hl.dsp.exec_cmd(iml_ipc .. " wallpaper toggle"))
-- ImL Media
create_bind({ vars.kbMediaToggle, "XF86AudioPlay", "XF86AudioPause" },
hl.dsp.exec_cmd(iml_ipc .. " shell mediaToggle"), locked)

create_bind({ vars.kbMediaNext, "XF86AudioNext" },
hl.dsp.exec_cmd(iml_ipc .. " shell mediaNext"), locked)

create_bind({ vars.kbMediaPrev, "XF86AudioPrev" },
hl.dsp.exec_cmd(iml_ipc .. " shell mediaPrevious"), locked)

create_bind({ vars.kbMediaStop, "XF86AudioStop" },
hl.dsp.exec_cmd(iml_ipc .. " shell mediaStop"), locked)
