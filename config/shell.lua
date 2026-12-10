-- 默认 Shell：Windows 用 PowerShell，Unix 优先 Zsh 回退 Bash
local utils = require("config.utils")

local M = {}

function M.apply(config)
	if utils.is_windows then
		-- 有 PowerShell 7 用 pwsh，否则回退到系统自带的 Windows PowerShell
		if utils.command_exists("pwsh.exe") then
			config.default_prog = { "pwsh.exe", "-NoLogo" }
		else
			config.default_prog = { "powershell.exe", "-NoLogo" }
		end
	else
		if utils.command_exists("zsh") then
			config.default_prog = { "zsh", "-l" }
		else
			config.default_prog = { "bash", "-l" }
		end
	end
end

return M
