	{ Id = "Settings", ScreenGui = "SettingsUI", Trigger = "Enabled", KeepWholeGui = true },
	-- [Fixes135] 🔔 What's New : cache le reste de l'UI + flou, comme les autres fenêtres
	{ Id = "WhatsNew", ScreenGui = "EventInfoGui", Trigger = "Visible", Path = { "WhatsNewPanel" }, KeepWholeGui = true },