-- 鼠标：左键选择即复制、右键粘贴、Ctrl+Alt 拖动移动窗口
local wezterm = require("wezterm")
local act = wezterm.action

local M = {}

function M.apply(config)
	config.mouse_bindings = {
		-- 左键选择（松开即复制到剪贴板；Ctrl+点击仍可打开链接）
		{
			event = { Up = { streak = 1, button = "Left" } },
			mods = "NONE",
			action = act.CompleteSelectionOrOpenLinkAtMouseCursor("Clipboard"),
		},
		-- 右键粘贴
		{
			event = { Down = { streak = 1, button = "Right" } },
			mods = "NONE",
			action = act.PasteFrom("Clipboard"),
		},
		-- Ctrl+Alt + 左键拖动 = 移动窗口
		{
			event = { Drag = { streak = 1, button = "Left" } },
			mods = "CTRL|ALT",
			action = act.StartWindowDrag,
		},
	}
end

return M
