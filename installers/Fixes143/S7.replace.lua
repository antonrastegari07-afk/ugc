	-- [Fixes143] 📱 LUNETTE DE SNIPER sur MOBILE : maintenir le bouton de visée = on vise dans la lunette,
	-- relâcher = UN tir puis on sort de la lunette. Seulement les vraies lunettes de sniper (le Sniper et
	-- les armes au viseur « Sniper » comme le Barrett) ; toutes les autres armes gardent le toucher = on/off.
	--   Réglage par arme (facultatif) : ADS.HoldFire = true (forcer) / false (désactiver).
	Extra.holdScope = function()
		local A = cfg.ADS
		if not IsMobile or not A or not A.Scope then return false end
		if A.HoldFire ~= nil then return A.HoldFire == true end
		return (tonumber(A.ScopeFOV) or 99) <= 28   -- Sniper (28) et viseur Sniper (22) ; pas le X4 (30)
	end
	Extra.createMobileAim = function()
		Extra.destroyMobileAim()
