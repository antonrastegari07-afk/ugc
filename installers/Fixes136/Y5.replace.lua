	effects:Set(effectMenu or menu)
	-- [Fixes136] 🎒 l'inventaire (CustomBackpack) se cache pendant une fenêtre, sauf KeepBackpack = true
	playerGui:SetAttribute("UIFocusHideBackpack", (menu ~= nil and menu.KeepBackpack ~= true) or nil)
