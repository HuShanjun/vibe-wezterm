-- 标签栏：简洁样式，占用最小空间
local M = {}

function M.apply(config)
	config.enable_tab_bar = true
	config.use_fancy_tab_bar = false -- 关掉圆角大标签
	config.tab_bar_at_bottom = false
	config.hide_tab_bar_if_only_one_tab = false -- 由 Leader+t 手动开关
	config.show_new_tab_button_in_tab_bar = false
	config.show_tab_index_in_tab_bar = true
	config.tab_max_width = 24
	config.window_frame = {
		font_size = 10.5,
	}
end

return M
