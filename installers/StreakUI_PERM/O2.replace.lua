	-- [StreakUI v5] installeur unique : récompenses permanentes + mot PERMANENT + OK vert + jours dorés
	-- [StreakUI v4] l'ancien code remet le bouton en gris foncé quand la streak est perdue
	--   (à l'ouverture de la fenêtre) : en mode OK, il reste toujours vert
	okBtn:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
		if claimMode then return end
		local G = Color3.fromRGB(40, 175, 75)
		if okBtn.BackgroundColor3 ~= G then
			okBtn.BackgroundColor3  = G
			okEdge.BackgroundColor3 = Color3.fromRGB(8, 65, 25)
		end
	end)
	updateClaimButton = function()   -- (local du script : refreshTrack voit la nouvelle version)
