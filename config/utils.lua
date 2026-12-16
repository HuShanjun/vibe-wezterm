-- 工具函数
local wezterm = require("wezterm")

local M = {}

M.is_windows = wezterm.target_triple:find("windows") ~= nil
M.is_macos = wezterm.target_triple:find("darwin") ~= nil

-- 配置根目录（.config/wezterm）：逐个候选目录探测，第一个含 config/constants.lua 的即为根
local function file_exists(path)
	local f = io.open(path, "r")
	if f then
		f:close()
		return true
	end
	return false
end

M.CONFIG_DIR = (function()
	local candidates = {}
	local cf = wezterm.config_file
	if cf then
		table.insert(candidates, cf:match("^(.*)[/\\][^/\\]+$"))
	end
	table.insert(candidates, wezterm.config_dir)
	table.insert(candidates, wezterm.home_dir .. "/.config/wezterm")
	for _, dir in ipairs(candidates) do
		if dir and file_exists(dir .. "/config/constants.lua") then
			return dir
		end
	end
	return wezterm.config_dir
end)()

-- 排除 AI 沙箱自带的可执行文件目录，只认真实安装的程序
local function is_real_path(line)
	local low = line:lower()
	return not (low:find("sandbox_runtime") or low:find("doubao"))
end

-- 命令是否存在（结果缓存，配置期间只探测一次）
local path_cache = {}

-- 返回命令的绝对路径，找不到返回 nil
function M.find_command(exe)
	if path_cache[exe] ~= nil then
		return path_cache[exe] or nil
	end
	local found = nil
	if M.is_windows then
		local ok, stdout = wezterm.run_child_process({ "where", exe })
		if ok and stdout then
			for line in stdout:gmatch("[^\r\n]+") do
				line = line:gsub("^%s+", ""):gsub("%s+$", "")
				if line ~= "" and is_real_path(line) then
					found = line
					break
				end
			end
		end
	else
		local shell = os.getenv("SHELL") or "/bin/sh"
		local ok, stdout = wezterm.run_child_process({ shell, "-lc", "command -v " .. exe })
		if ok and stdout then
			local line = stdout:gsub("^%s+", ""):gsub("%s+$", "")
			if line ~= "" then
				found = line
			end
		end
	end
	path_cache[exe] = found or false
	return found
end

-- 命令是否存在
function M.command_exists(exe)
	return M.find_command(exe) ~= nil
end

-- 列出目录下的图片文件（绝对路径，已排序）
function M.list_images(dir, exts)
	local out = {}
	local ok, entries = pcall(wezterm.read_dir, dir)
	if not ok or not entries then
		return out
	end
	for _, path in ipairs(entries) do
		for _, ext in ipairs(exts or { ".jpg", ".jpeg", ".png", ".webp" }) do
			if path:lower():sub(-#ext) == ext then
				table.insert(out, path)
				break
			end
		end
	end
	table.sort(out)
	return out
end

return M
