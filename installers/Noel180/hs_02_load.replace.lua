	owners[uid] = validRecord(v) and { serial = v.serial, gold = v.gold == true } or false
	if owners[uid] == false and STOCK > 0 then
		-- [Noel180] numéro réservé (achat en cours) : clé à part « hold_ », jamais lue comme un marteau
		local okH, h = get("hold_" .. uid)
		if okH and validRecord(h) then holds[uid] = h.serial end
	end
