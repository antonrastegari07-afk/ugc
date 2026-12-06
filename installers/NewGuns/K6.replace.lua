	if mx > 0 and rec.streak < mx then
		-- [NewGuns v1] avant de remettre les claims à zéro : les armes « pour toujours » déjà
		-- réclamées sont notées à part → le joueur les GARDE dans le nouveau cycle.
		for day in pairs(rec.claimedSet) do
			local r = Config.Rewards[day]
			if r and r.type == "perm" and r.forever == true then
				rec.unlocked = rec.unlocked or {}
				rec.unlocked[r.toolName] = r.kind
			end
		end
		rec.claimedSet = {}
