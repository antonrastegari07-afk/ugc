	{ Id = "DailyTool", ScreenGui = "Daily tool", Trigger = "Visible", Path = { "DailyTool" } },
	-- [ServerPanel152] 🌐 panel des serveurs (Servers ▸ ShopFrame). AVANT : si une autre fenêtre était
	--   ouverte (How to Play, Quest, Shop…), UIFocus cachait « Servers » dès son ouverture → son script
	--   croyait qu'on l'avait fermé et le refermait. « FIND MATCH » semblait juste fermer la popup.
	--   Maintenant c'est une fenêtre comme les autres : elle passe DEVANT, puis l'autre revient à sa fermeture.
	--   CameraEffects = false : il a déjà son propre flou, et on ne touche pas au FOV des armes en PvP.
	{ Id = "Servers", ScreenGui = "Servers", Trigger = "Visible", Path = { "ShopFrame" }, KeepWholeGui = true,
		CameraEffects = false, KeepScreenGuis = { "ServerBrowserOverlay" } },
