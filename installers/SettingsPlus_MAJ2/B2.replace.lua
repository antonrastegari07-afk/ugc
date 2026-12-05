			-- ❄️ effets personnels (toi seul les vois)   [SettingsPlus v2] plus de choix d'atmosphère, quantité réglable
			{ type = "header", text = "EFFECTS" },
			{ type = "dropdown", key = "SettingFollowFX", label = "Falling Effects", default = 0,
				desc = "Only you see them. They pause near the start and end islands.",
				options = {
					{ value = 0, name = "Off" },
					{ value = 1, name = "Snow",          icon = "❄️" },
					{ value = 2, name = "Autumn Leaves", icon = "🍂" },
				} },
			{ type = "stepper", key = "SettingFollowFXAmount", label = "Effect Amount",
				min = 10, max = 200, step = 10, default = 100, suffix = "%" },
