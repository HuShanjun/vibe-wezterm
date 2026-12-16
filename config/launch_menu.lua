-- 启动菜单（Leader + p）：只列出本机真实装了的程序，避免选中后报错
local wezterm = require("wezterm")
local utils = require("config.utils")

local M = {}

local function file_exists(path)
	local f = io.open(path, "r")
	if f then
		f:close()
		return true
	end
	return false
end

-- 把一个命令加进菜单（命令不存在则跳过）
local function add(menu, label, exe, args)
	if utils.command_exists(exe) then
		table.insert(menu, { label = label, args = args or { exe } })
	end
end

function M.apply(config)
	local menu = {}

	-- nushell 优先列在最前（默认 shell）
	local nu = utils.find_command("nu.exe") or utils.find_command("nu")
	if nu then
		table.insert(menu, { label = "Nushell", args = { nu, "-l" } })
	end

	if utils.is_windows then
		add(menu, "PowerShell 7 (pwsh)", "pwsh.exe", { "pwsh.exe", "-NoLogo" })
		add(menu, "Windows PowerShell", "powershell.exe", { "powershell.exe", "-NoLogo" })
		add(menu, "Command Prompt", "cmd.exe", { "cmd.exe" })

		-- Git Bash
		local git_bash = "C:/Program Files/Git/bin/bash.exe"
		if file_exists(git_bash) then
			table.insert(menu, { label = "Bash (Git Bash)", args = { git_bash, "-li" } })
		end

		-- WSL 发行版（有则自动列出）
		if utils.command_exists("wsl.exe") then
			local ok, stdout = wezterm.run_child_process({ "wsl.exe", "-l", "-q" })
			if ok and stdout then
				for distro in stdout:gmatch("[^\r\n]+") do
					distro = distro:gsub("%z", ""):gsub("^%s+", ""):gsub("%s+$", "")
					if distro ~= "" then
						table.insert(menu, {
							label = "WSL: " .. distro,
							args = { "wsl.exe", "-d", distro, "--cd", "~" },
						})
					end
				end
			end
		end
	else
		add(menu, "Zsh", "zsh")
		add(menu, "Bash", "bash")
	end

	-- 编辑器
	add(menu, "Neovim", "nvim")
	add(menu, "Helix", "hx")

	-- AI 编程助手
	add(menu, "OpenCode", "opencode")
	add(menu, "Claude Code", "claude")
	add(menu, "Aider", "aider")

	-- TUI 工具
	add(menu, "Lazygit", "lazygit")
	add(menu, "Btop", "btop")

	-- 自定义示例（改成自己的路径即可）
	-- table.insert(menu, { label = "My Project", args = { "nvim", "." }, cwd = "D:/projects/my-project" })
	-- table.insert(menu, { label = "Dev Server", args = { "bash", "-c", "cd ~/project && npm run dev" } })

	config.launch_menu = menu
end

return M
