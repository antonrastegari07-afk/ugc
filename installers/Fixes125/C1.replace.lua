			{ type = "toggle", key = "SettingAutoFire", label = "Auto-Fire (Mobile)", default = true },

			-- [Fixes125] boutons PvP du mobile : place + taille (écran d'édition plein écran)
			{ type = "header", text = "PvP BUTTONS", mobileOnly = true },
			{ type = "action", label = "Edit PvP Buttons", button = "EDIT", run = "OpenPvPButtonEditor", mobileOnly = true },
