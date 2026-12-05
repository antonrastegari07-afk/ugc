_G.MultiplierRegistry = {
	-- pour les autres scripts serveur (ex. futur abonnement) : enregistre un changement
	Note = function(userId, passKey, field, value, src)
		if not BY_KEY[passKey] or (field ~= "gp" and field ~= "pb" and field ~= "vg" and field ~= "sb") then return end
		task.spawn(commit, tonumber(userId), { [passKey] = { [field] = value }, src = src })
	end,
}
