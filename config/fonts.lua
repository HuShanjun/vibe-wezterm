-- 字体配置：内嵌 Maple Mono NF CN（放在 fonts/ 目录，无需系统安装）
local wezterm = require("wezterm")
local constants = require("config.constants")
local utils = require("config.utils")

local M = {}

function M.apply(config)
	-- 直接从配置目录加载字体文件
	config.font_dirs = { utils.CONFIG_DIR .. "/fonts" }

	config.font = wezterm.font_with_fallback({
		{
			family = constants.FONT_FAMILY,
			weight = "Regular",
			harfbuzz_features = { "calt=1", "clig=1", "liga=1" },
		},
		{ family = "Microsoft YaHei UI" },
		{ family = "Noto Sans SC" },
	})

	config.font_size = constants.FONT_SIZE
	config.line_height = 1.0
	config.cell_width = 1.0
	config.warn_about_missing_glyphs = false

	-- Windows 上的字形渲染（LCD 次像素，中文更锐利）
	config.freetype_load_target = "HorizontalLcd"
	config.freetype_render_target = "HorizontalLcd"
	config.freetype_load_flags = "NO_HINTING"
end

return M
