-- 外观：渲染后端、帧率、配色、透明度、内边距
local constants = require("config.constants")

local M = {}

function M.apply(config)
	-- GPU 加速（微星/老显卡如遇到黑屏，改成 "OpenGL"）
	config.front_end = "WebGpu"
	config.max_fps = 120
	config.animation_fps = 120
	config.cursor_blink_ease_in = "Constant"
	config.cursor_blink_ease_out = "Constant"

	-- 配色
	config.color_scheme = constants.DEFAULT_COLOR_SCHEME

	-- 透明背景
	config.window_background_opacity = 0.92
	config.text_background_opacity = 1.0

	-- 留白
	config.window_padding = {
		left = 12,
		right = 12,
		top = 10,
		bottom = 10,
	}

	-- 非活动窗格变暗，焦点一目了然
	config.inactive_pane_hsb = {
		saturation = 0.8,
		brightness = 0.7,
	}
end

return M
