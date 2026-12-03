		local CAMS = hasCam and { "follow", "pov", "free" } or { "follow", "free" }
		local CAM_LABEL = { follow = "🎥 Suivie", pov = "👁️ Sa vue", free = "🕹️ Libre" }
		btn(CAM_LABEL.follow, IS_MOBILE and 72 or 90, function(b)
