-- ============================================================
--  WezTerm 配置入口
--  路径: C:\Users\<用户名>\.config\wezterm\wezterm.lua
--  结构: 每个功能领域一个模块，见 config/ 目录
--  改完保存即自动生效（自动重载已开启）
-- ============================================================

local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- 定位配置根目录（不依赖 debug 库，兼容被 ~/.wezterm.lua 之类的入口 dofile）
local function file_exists(path)
	local f = io.open(path, "r")
	if f then
		f:close()
		return true
	end
	return false
end

local function resolve_config_dir()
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
end

local config_dir = resolve_config_dir()
package.path = config_dir .. "/?.lua;" .. config_dir .. "/?/init.lua;" .. package.path

local modules = {
	"config.fonts",       -- 字体
	"config.appearance",  -- 外观 / 配色 / 透明度 / 渲染后端
	"config.window",      -- 窗口行为
	"config.tab_bar",     -- 标签栏样式
	"config.cursor",      -- 光标
	"config.shell",       -- 默认 Shell（跨平台自动选择）
	"config.launch_menu", -- 启动菜单
	"config.ssh_domains", -- SSH 域
	"config.background",  -- 背景图片
	"config.hyperlink",   -- 超链接规则
	"config.keybindings", -- 快捷键
	"config.mouse",       -- 鼠标
	"config.events",      -- 事件 / 自动重载
	"config.advanced",    -- 高级设置
}

for _, name in ipairs(modules) do
	local ok, module = pcall(require, name)
	if ok and module and module.apply then
		module.apply(config)
	elseif not ok then
		wezterm.log_error(string.format("模块加载失败 %s: %s", name, tostring(module)))
	end
end

return config
