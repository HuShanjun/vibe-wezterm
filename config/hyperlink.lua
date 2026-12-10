-- 超链接规则：Ctrl + 点击即可打开
local M = {}

function M.apply(config)
	config.hyperlink_rules = {
		-- 包裹在 () [] {} <> 里的 URL（优先匹配，避免把括号带进链接）
		{ regex = "\\(((?:https?|ftp)://[^\\)]+)\\)", format = "$1" },
		{ regex = "\\[((?:https?|ftp)://[^\\]]+)\\]", format = "$1" },
		{ regex = "\\{((?:https?|ftp)://[^\\}]+)\\}", format = "$1" },
		{ regex = "<((?:https?|ftp)://[^>]+)>", format = "$1" },

		-- 普通 URL
		{ regex = "\\b\\w+://[^\\s\"']+", format = "$0" },

		-- 邮箱
		{ regex = "\\b[\\w.+-]+@[\\w-]+\\.[\\w.-]+", format = "mailto:$0" },

		-- Windows 路径，如 C:\Users\name\file.txt
		{ regex = "\\b([A-Za-z]:\\\\[^\\s\"']*[\\w\\-.])", format = "file:///$1" },
	}
end

return M
