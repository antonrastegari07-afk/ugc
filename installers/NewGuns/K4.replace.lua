		if r.type == "perm" and r.kind == kind and rec.claimedSet[day] and (s >= day or r.forever == true) then out[r.toolName] = true end
		-- [NewGuns v1] jour « pour toujours » réclamé → noté à part (survit au reset de la streak)
		if r.type == "perm" and r.forever == true and rec.claimedSet[day] then
			rec.unlocked = rec.unlocked or {}
			rec.unlocked[r.toolName] = r.kind
		end
	end
	-- [NewGuns v1] débloqués POUR TOUJOURS (sauvegardés à part : restent même si la streak repart à 0)
	for name, k in pairs(rec.unlocked or {}) do
		if k == kind then out[name] = true end
	end
	return out
