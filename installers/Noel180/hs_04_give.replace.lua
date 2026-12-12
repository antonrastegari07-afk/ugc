	granting[uid] = true
	local rec
	if holds[uid] then
		rec = writeRec(uid, holds[uid], false)         -- [Noel180] sa réservation devient son marteau (même numéro)
	else
		rec = allocate(player, false, true)            -- [Noel180] palier payé : toujours honoré
	end
	granting[uid] = nil
	if not rec then return false end
	holds[uid] = nil
	owners[uid] = { serial = rec.serial, gold = rec.gold == true }
