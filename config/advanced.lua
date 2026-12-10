-- 高级设置：滚动缓冲、OSC52 剪贴板、输入法、更新检查等
local constants = require("config.constants")

local M = {}

function M.apply(config)
	-- 滚动缓冲区 20000 行
	config.scrollback_lines = constants.SCROLLBACK_LINES
	config.enable_scroll_bar = false

	-- OSC 52：WezTerm 默认开启，远程 Vim / Helix 可直接读写系统剪贴板
	-- （旧版配置里的 osc52 / allow_osc52 字段在当前版本已不存在，无需设置）

	-- 中文输入法（IME）行为更原生
	config.allow_win32_input_mode = true

	-- 细节
	config.audible_bell = "Disabled"
	config.check_for_updates = false
	config.default_workspace = "default"
end

return M
