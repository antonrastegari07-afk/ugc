	-- [InvFix152] 🧹 BARRE SANS TROUS : les cases 1 à 10 sont tassées vers la gauche en gardant l'ordre choisi.
	--   Avant : une arme temporaire absente (roue, série, arme d'event…) ou un aller-retour PvP / obby
	--   gardait sa case réservée → trous dans la barre (et sur mobile, des outils cachés hors de l'écran).
	--   L'ordre sauvegardé du joueur sert toujours : seuls les vides sont enlevés. L'inventaire (cases > 10)
	--   ne bouge pas (ce que le joueur y a rangé y reste).
	do
		local FULL = CONFIG.HOTBAR_SLOTS_FULL
		local n = 0
		local packed = {}
		for s = 1, FULL do
			if slots[s] then n = n + 1; packed[n] = slots[s] end
		end
		for s = 1, FULL do slots[s] = packed[s] end
	end
	slotTools = slots
	rebuildSlotOf()
end
