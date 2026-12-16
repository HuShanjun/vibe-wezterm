-- 默认 Shell：优先 nushell，找不到时按平台回退
--   Windows: nu -> pwsh -> powershell
--   Unix:    nu -> zsh -> bash
local utils = require("config.utils")

local M = {}

function M.apply(config)
	-- 第一优先：nushell（用绝对路径，避免 PATH 差异导致启动失败）
	local nu = utils.find_command("nu.exe") or utils.find_command("nu")
	if nu then
		config.default_prog = { nu, "-l" }
		return
	end

	if utils.is_windows then
		-- 其次 PowerShell 7，最后系统自带的 Windows PowerShell
		local pwsh = utils.find_command("pwsh.exe")
		if pwsh then
			config.default_prog = { pwsh, "-NoLogo" }
		else
			config.default_prog = { "powershell.exe", "-NoLogo" }
		end
	else
		local zsh = utils.find_command("zsh")
		if zsh then
			config.default_prog = { zsh, "-l" }
		else
			config.default_prog = { "bash", "-l" }
		end
	end
end

return M