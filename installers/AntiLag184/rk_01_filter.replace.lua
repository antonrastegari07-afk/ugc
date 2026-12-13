	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	-- [AntiLag184] 🚀 FIX RPG : la roquette explosait sur des pièces INVISIBLES ou non solides des maps
	--   (lasers, zones, boîtes de texte 3D…) → explosion à côté de la cible = pas de dégâts, pas de chiffre.
	--   Maintenant elle les TRAVERSE (comme les balles). Une partie d'un perso (joueur ou bot) n'est JAMAIS
	--   traversée, même transparente. Liste propre (sans trou) pour que tout soit bien ignoré.
	local alIgnore = {}
	for _, v in pairs(opts.ignore or {}) do
		if typeof(v) == "Instance" then alIgnore[#alIgnore + 1] = v end
	end
	params.FilterDescendantsInstances = alIgnore
	local function alPassThrough(inst)
		if not inst or not inst:IsA("BasePart") or inst:IsA("Terrain") then return false end
		local m = inst:FindFirstAncestorWhichIsA("Model")
		while m do
			if m:FindFirstChildOfClass("Humanoid") then return false end
			m = m:FindFirstAncestorWhichIsA("Model")
		end
		return inst.CanCollide == false or inst.Transparency >= 1
			or inst.Name == "Effect" or inst.Name == "Rocket" or inst.Name == "Bullet"
	end
