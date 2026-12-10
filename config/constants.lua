-- 常量定义：配色方案列表、字体名、字号等全局常量
local wezterm = require("wezterm")

local M = {}

M.FONT_FAMILY = "Maple Mono NF CN"
M.FONT_SIZE = 11.5
M.SCROLLBACK_LINES = 20000
M.DEFAULT_COLOR_SCHEME = "Catppuccin Mocha"

-- 10 种精选配色；不存在的名字会被自动过滤，避免配置报错
M.COLOR_SCHEME_CANDIDATES = {
	"Catppuccin Mocha",   -- 深色，柔和，默认推荐
	"Catppuccin Latte",   -- 浅色，适合白天
	"Tokyo Night",        -- 深色，日系风格
	"Ayu Mirage",         -- 深色，低对比度
	"One Dark (Gogh)",      -- 经典 Atom 风格
	"Dracula",              -- 深色，高对比度
	"Gruvbox Dark (Gogh)",  -- 复古暖色调
	"Nord (Gogh)",          -- 冷色调，北欧风
	"Solarized Dark (Gogh)", -- 经典护眼配色
	"rose-pine",            -- 深色，优雅简约
}

M.COLOR_SCHEMES = {}
do
	local builtin = {}
	local ok, schemes = pcall(function()
		return wezterm.color.get_builtin_schemes()
	end)
	if ok and schemes then
		builtin = schemes
	end
	for _, name in ipairs(M.COLOR_SCHEME_CANDIDATES) do
		if next(builtin) == nil or builtin[name] then
			table.insert(M.COLOR_SCHEMES, name)
		else
			wezterm.log_error("配色方案不存在，已跳过: " .. name)
		end
	end
	if #M.COLOR_SCHEMES == 0 then
		M.COLOR_SCHEMES = { M.DEFAULT_COLOR_SCHEME }
	end
end

return M
