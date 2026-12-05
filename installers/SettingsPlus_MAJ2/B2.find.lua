			{ type = "dropdown", key = "SettingAtmo", label = "Atmosphere", default = "auto", options = "atmoOptions" },
			-- ❄️ effets personnels (toi seul les vois)
			{ type = "header", text = "EFFECTS" },
			{ type = "dropdown", key = "SettingFollowFX", label = "Falling Effects", default = 0,
				desc = "Only you see them. They pause near the start and end islands.",
				options = {
					{ value = 0, name = "Off",           icon = "🚫" },
					{ value = 1, name = "Snow",          icon = "❄️" },
					{ value = 2, name = "Autumn Leaves", icon = "🍂" },
				} },
