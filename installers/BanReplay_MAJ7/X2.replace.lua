			if not r.player.Parent then
				-- parti : on garde la fenêtre 60 s (un ban juste après le départ peut encore la sauver)
				r.goneAt = r.goneAt or now
				if now - r.goneAt > 60 then
					-- [BanReplay v7] lancé depuis un autre serveur : sauvegarde automatique avant d'oublier
					if r.onExpire then pcall(r.onExpire, "le joueur est parti") end
					rec[uid] = nil
				end
			elseif r.manualUntil and now > r.manualUntil and not r.byAnticheat then
				if r.onExpire then pcall(r.onExpire, "fin des 10 min") end   -- [BanReplay v7]
