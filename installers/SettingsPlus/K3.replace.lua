			-- 🌌 [SettingsPlus v1] ciel + atmosphère (liste lue dans Lighting et AdminAbuse_Skies)
			{ type = "header", text = "SKY" },
			{ type = "dropdown", key = "SettingSky", label = "Sky", default = "day", options = "skyOptions" },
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
			{ type = "header", text = "HUD" },
			{ type = "toggle", key = "SettingExtraBillboards", label = "Head Tags", default = true },
			{ type = "choice", key = "SettingPointStyle", label = "Points Style", default = 0,
				watchAttrs = { "IsVIP" },
				options = {
					{ value = 0, name = "Classic" },
					{ value = 1, name = "VIP Gold", icon = "rbxassetid://93460778559039", offer = "vip",
						locked = "Requires the VIP gamepass.",
						owned = function(p) return p:GetAttribute("IsVIP") == true end },
				} },
