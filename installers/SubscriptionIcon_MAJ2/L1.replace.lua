	img.ScaleType = Enum.ScaleType.Fit
	local boost = GIFT_CONFIG.ICON_SCALE and GIFT_CONFIG.ICON_SCALE[iconId]   -- [SubIcon v2] ex. VIP un peu plus gros
	if boost then heightPx = math.floor(heightPx * boost) end
	local ratio = GIFT_CONFIG.ICON_RATIO[iconId]

