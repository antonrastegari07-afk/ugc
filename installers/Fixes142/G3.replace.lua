local function setupPlayer(player)
	-- [Fixes142] entrée / sortie du PvP (bouton, TP, changement de serveur) → compte à jour tout de suite
	player:GetAttributeChangedSignal("InArena"):Connect(function() updateDisplay() end)
