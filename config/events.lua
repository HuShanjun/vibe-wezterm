-- 事件：自动重载配置、窗口标题显示当前目录
local wezterm = require("wezterm")

local M = {}

function M.apply(config)
	-- 保存配置后自动生效
	config.automatically_reload_config = true

	wezterm.on("format-window-title", function(tab)
		local pane = tab.active_pane
		local cwd = pane and pane.current_working_dir
		if type(cwd) == "table" and cwd.file_path then
			local name = cwd.file_path:gsub("[/\\]+$", ""):match("([^/\\]+)$")
			if name then
				return "WezTerm - " .. name
			end
		end
		return "WezTerm"
	end)
end

return M
