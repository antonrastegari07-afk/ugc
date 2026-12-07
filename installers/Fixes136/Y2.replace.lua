	pg:GetAttributeChangedSignal("LoaderRevealed"):Connect(upd)
	pg:GetAttributeChangedSignal("UIFocusHideBackpack"):Connect(upd)   -- [Fixes136] fenêtre ouverte
	player:GetAttributeChangedSignal("DeathScreen"):Connect(upd)        -- [Fixes136] écran de mort
end)
