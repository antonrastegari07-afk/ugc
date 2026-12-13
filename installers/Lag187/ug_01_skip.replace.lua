	if not outerFrame then return end
	-- [Lag187] le serveur renvoie l'état des stocks toutes les ~6 s : on ne recrée le dégradé
	-- que si la carte change d'état (ou s'il manque), au lieu de 119 dégradés neufs à chaque envoi
	if (not wasActive) ~= (not isActive) or not outerFrame:FindFirstChildOfClass("UIGradient") then
		attachGradient(outerFrame, not isActive)
	end
