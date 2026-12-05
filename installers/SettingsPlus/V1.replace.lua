-- 👑 [SettingsPlus v1] Ouvert par Settings > Points Style > « VIP Gold » quand on n'a pas le VIP.
--    Passe au-dessus du panneau Settings le temps de l'affichage. Ne compte pas dans
--    la fréquence des popups automatiques.
_G.ShowVIPOffer = function()
	if hasGamepass() ~= false then return end   -- déjà VIP (ou vérification impossible) → rien
	if screenGui:IsA("ScreenGui") and screenGui.DisplayOrder < 12 then
		screenGui:SetAttribute("BaseDisplayOrder", screenGui.DisplayOrder)
		screenGui.DisplayOrder = 12
	end
	showFrame()
	task.spawn(function()
		while frame.Visible do frame:GetPropertyChangedSignal("Visible"):Wait() end
		local base = screenGui:GetAttribute("BaseDisplayOrder")
		if base ~= nil then
			screenGui.DisplayOrder = base
			screenGui:SetAttribute("BaseDisplayOrder", nil)
		end
	end)
end

-- Si le joueur achète le pass pendant la partie
