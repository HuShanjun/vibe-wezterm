-- 光标：平滑闪烁的竖线
local M = {}

function M.apply(config)
	config.default_cursor_style = "BlinkingBar"
	config.cursor_blink_rate = 500
	config.cursor_blink_ease_in = "Constant"
	config.cursor_blink_ease_out = "Constant"
	config.cursor_thickness = "2px"
end

return M
