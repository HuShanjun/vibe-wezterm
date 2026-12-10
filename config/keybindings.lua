-- 快捷键：全部以 Ctrl+a 为 Leader（类似 tmux）
local wezterm = require("wezterm")
local act = wezterm.action
local constants = require("config.constants")

local M = {}

-- 配色方案选择器
local function choose_color_scheme(window, pane)
	local choices = {}
	for i, name in ipairs(constants.COLOR_SCHEMES) do
		table.insert(choices, { id = tostring(i), label = name })
	end

	window:perform_action(
		act.InputSelector({
			title = "配色方案",
			description = "方向键选择，回车确认",
			choices = choices,
			fuzzy = true,
			action = wezterm.action_callback(function(win, _pane, _id, label)
				if not label then
					return
				end
				local overrides = win:get_config_overrides() or {}
				overrides.color_scheme = label
				win:set_config_overrides(overrides)
			end),
		}),
		pane
	)
end

-- 显示 / 隐藏标签栏
local function toggle_tab_bar(window)
	local overrides = window:get_config_overrides() or {}
	if overrides.enable_tab_bar == nil then
		overrides.enable_tab_bar = false
	else
		overrides.enable_tab_bar = not overrides.enable_tab_bar
	end
	window:set_config_overrides(overrides)
end

-- 把剪贴板内容当作键盘输入直接发送（远程 Vim / 输入法友好）
local function send_clipboard(window, pane)
	local ok, text = pcall(function()
		return window:get_clipboard("Clipboard")
	end)
	if ok and type(text) == "string" and #text > 0 then
		window:perform_action(act.SendString(text), pane)
	else
		window:perform_action(act.PasteFrom("Clipboard"), pane)
	end
end

function M.apply(config)
	-- Leader 键：Ctrl+a
	config.leader = { key = "a", mods = "CTRL", timeout_milliseconds = 1000 }

	config.keys = {
		-- 窗口
		{ key = "F11", mods = "NONE", action = act.ToggleFullScreen },
		{ key = "m", mods = "LEADER", action = act.Hide },

		-- 标签页
		{ key = "n", mods = "LEADER", action = act.SpawnTab("CurrentPaneDomain") },
		{ key = "w", mods = "LEADER", action = act.CloseCurrentTab({ confirm = true }) },
		{ key = "Tab", mods = "LEADER", action = act.ActivateTabRelative(1) },
		{ key = "t", mods = "LEADER", action = wezterm.action_callback(toggle_tab_bar) },

		-- 窗格分割：\ 左右分，- 上下分
		{ key = "\\", mods = "LEADER", action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }) },
		{ key = "-", mods = "LEADER", action = act.SplitVertical({ domain = "CurrentPaneDomain" }) },

		-- 窗格焦点
		{ key = "LeftArrow", mods = "LEADER", action = act.ActivatePaneDirection("Left") },
		{ key = "RightArrow", mods = "LEADER", action = act.ActivatePaneDirection("Right") },
		{ key = "UpArrow", mods = "LEADER", action = act.ActivatePaneDirection("Up") },
		{ key = "DownArrow", mods = "LEADER", action = act.ActivatePaneDirection("Down") },

		-- 窗格大小（Ctrl+Shift + 方向键）
		{ key = "LeftArrow", mods = "CTRL|SHIFT", action = act.AdjustPaneSize({ "Left", 3 }) },
		{ key = "RightArrow", mods = "CTRL|SHIFT", action = act.AdjustPaneSize({ "Right", 3 }) },
		{ key = "UpArrow", mods = "CTRL|SHIFT", action = act.AdjustPaneSize({ "Up", 3 }) },
		{ key = "DownArrow", mods = "CTRL|SHIFT", action = act.AdjustPaneSize({ "Down", 3 }) },

		-- 关闭当前窗格
		{ key = "w", mods = "CTRL|SHIFT", action = act.CloseCurrentPane({ confirm = true }) },

		-- 搜索 / 命令 / 滚动
		{ key = "/", mods = "LEADER", action = act.Search("CurrentSelectionOrEmptyString") },
		{ key = "p", mods = "LEADER", action = act.ShowLauncher },
		{ key = "Space", mods = "LEADER", action = act.ActivateCommandPalette },
		{ key = "k", mods = "LEADER", action = act.ClearScrollback("ScrollbackOnly") },
		{ key = "c", mods = "LEADER", action = act.ActivateCopyMode },
		{ key = "Home", mods = "LEADER", action = act.ScrollToTop },
		{ key = "End", mods = "LEADER", action = act.ScrollToBottom },

		-- 配色 / SSH / 粘贴
		{ key = "s", mods = "LEADER", action = wezterm.action_callback(choose_color_scheme) },
		{ key = "o", mods = "LEADER", action = act.ShowLauncherArgs({ flags = "FUZZY|DOMAINS" }) },
		{ key = "v", mods = "LEADER", action = act.PasteFrom("Clipboard") },
		{ key = "v", mods = "CTRL|SHIFT", action = wezterm.action_callback(send_clipboard) },

		-- 复制（Ctrl+Shift+C）
		{ key = "c", mods = "CTRL|SHIFT", action = act.CopyTo("Clipboard") },

		-- 字号
		{ key = "=", mods = "CTRL", action = act.IncreaseFontSize },
		{ key = "-", mods = "CTRL", action = act.DecreaseFontSize },
		{ key = "0", mods = "CTRL", action = act.ResetFontSize },

		-- 重载配置
		{ key = "r", mods = "CTRL|SHIFT", action = act.ReloadConfiguration },
	}

	-- 复制模式追加 Vim 键位（h/j/k/l 移动）
	local ok, defaults = pcall(function()
		return wezterm.gui.default_key_tables()
	end)
	if ok and defaults and defaults.copy_mode then
		local copy_mode = defaults.copy_mode
		local vim = {
			{ key = "h", mods = "NONE", action = act.CopyMode("MoveLeft") },
			{ key = "j", mods = "NONE", action = act.CopyMode("MoveDown") },
			{ key = "k", mods = "NONE", action = act.CopyMode("MoveUp") },
			{ key = "l", mods = "NONE", action = act.CopyMode("MoveRight") },
			{ key = "y", mods = "NONE", action = act.Multiple({ act.CopyTo("Clipboard"), act.CopyMode("Close") }) },
		}
		for _, binding in ipairs(vim) do
			table.insert(copy_mode, 1, binding)
		end
		config.key_tables = { copy_mode = copy_mode }
	end
end

return M
