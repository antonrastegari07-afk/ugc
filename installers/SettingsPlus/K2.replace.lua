			{ type = "toggle", key = "SettingMusicEnabled", label = "Music", default = true },
			{ type = "stepper", key = "SettingMusicVolume", label = "Music Volume",
				min = 0, max = 100, step = 5, default = 10, suffix = "%" },
			-- 🎵 [SettingsPlus v1] lecteur : pause, avancer, musique suivante / précédente, choisir la musique
			{ type = "header", text = "MUSIC PLAYER" },
			{ type = "dropdown", key = "SettingMusicStyle", label = "Music Style", default = 0,
				options = musicStyleOptions },
			{ type = "music", label = "Now Playing" },
		},
