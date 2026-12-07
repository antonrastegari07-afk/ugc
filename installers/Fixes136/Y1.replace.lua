	-- [Fixes136] cachée aussi pendant l'écran de mort et pendant une fenêtre (Settings, boutiques…)
	local hideNow = player:GetAttribute("DeathScreen") == true
		or (pgL ~= nil and pgL:GetAttribute("UIFocusHideBackpack") == true)
	root.Visible = coreWanted and not loading and not hideNow   -- [Fixes132]
