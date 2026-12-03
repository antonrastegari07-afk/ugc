		--  [BanReplay v5] vue « suivie » retirée : il reste Libre (défaut) et Sa vue
		local CAMS = hasCam and { "free", "pov" } or { "free" }
		local CAM_LABEL = { follow = "🎥 Suivie", pov = "👁️ Sa vue", free = "🕹️ Libre" }
		btn(CAM_LABEL.free, IS_MOBILE and 72 or 90, function(b)
