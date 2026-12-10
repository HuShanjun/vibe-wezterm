-- 窗口：初始尺寸、边框、关闭确认、新窗口工作目录
local wezterm = require("wezterm")

local M = {}

function M.apply(config)
	config.initial_cols = 120
	config.initial_rows = 32

	-- 保留系统标题栏 + 可拖拽缩放（有最小化/最大化/关闭按钮）
	-- 想要无边框外观可改成 "RESIZE"，但那样就没有关闭按钮了
	config.window_decorations = "TITLE | RESIZE"
	config.adjust_window_size_when_changing_font_size = false
	config.window_close_confirmation = "NeverPrompt"

	-- 新窗口 / 新标签的默认目录
	config.default_cwd = wezterm.home_dir
end

return M
