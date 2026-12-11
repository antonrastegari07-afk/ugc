player.AttributeChanged:Connect(function(name)
	-- [LagClient164] seulement les 2 attributs du joueur que le sac lit vraiment. Avant : TOUT attribut
	--   relançait le calcul du sac, donc chaque seconde (l'attribut « Points » monte de 1 / s).
	if name == "InArena" or name == "DeathScreen" then queueRefresh() end   -- ex: InArena → change de layout (pvp/obby)
end)