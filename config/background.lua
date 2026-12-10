-- 背景图片：固定或随机切换
-- 图片放在 images/ 目录，文件名 01.jpg ~ 09.jpg
local wezterm = require("wezterm")
local utils = require("config.utils")

local M = {}

-- ============ 修改这里即可调整行为 ============
local options = {
	enabled = true, -- 是否启用背景图（默认开启；想用纯色就改 false）
	random = false, -- true = 定时随机切换
	fixed_image = "03.jpg", -- random = false 时使用
	interval_minutes = 5, -- 随机切换间隔（分钟）
	opacity = 1.0, -- 背景图整体不透明度
	image_hsb = {
		brightness = 0.08, -- 亮度调低，保证文字可读
	},
}
-- =============================================

local image_dir = utils.CONFIG_DIR .. "/images"

local function apply_image(config, path)
	config.window_background_image = path
	config.window_background_image_hsb = options.image_hsb
	config.window_background_opacity = options.opacity
end

function M.apply(config)
	if not options.enabled then
		return
	end

	local images = utils.list_images(image_dir)
	if #images == 0 then
		wezterm.log_error("背景图目录为空: " .. image_dir)
		return
	end

	local chosen = image_dir .. "/" .. options.fixed_image
	if not options.random then
		-- 固定图不存在时退回到第一张
		local exists = false
		for _, p in ipairs(images) do
			if p:gsub("\\", "/"):lower() == chosen:gsub("\\", "/"):lower() then
				exists = true
				chosen = p
				break
			end
		end
		if not exists then
			chosen = images[1]
		end
		apply_image(config, chosen)
		return
	end

	-- 随机模式：首次挑一张，之后由 update-status 定时轮换
	math.randomseed(os.time())
	local idx = math.random(#images)
	apply_image(config, images[idx])
	wezterm.GLOBAL.bg_index = idx
	wezterm.GLOBAL.bg_next = os.time() + options.interval_minutes * 60

	wezterm.on("update-status", function(window)
		if os.time() < (wezterm.GLOBAL.bg_next or 0) then
			return
		end
		local list = utils.list_images(image_dir)
		if #list == 0 then
			return
		end
		local next_index = ((wezterm.GLOBAL.bg_index or 0) % #list) + 1
		wezterm.GLOBAL.bg_index = next_index
		wezterm.GLOBAL.bg_next = os.time() + options.interval_minutes * 60
		local overrides = window:get_config_overrides() or {}
		overrides.window_background_image = list[next_index]
		window:set_config_overrides(overrides)
	end)
end

return M
