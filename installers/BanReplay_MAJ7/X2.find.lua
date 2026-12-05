			if not r.player.Parent then
				-- parti : on garde la fenêtre 60 s (un ban juste après le départ peut encore la sauver)
				r.goneAt = r.goneAt or now
				if now - r.goneAt > 60 then rec[uid] = nil end
			elseif r.manualUntil and now > r.manualUntil and not r.byAnticheat then
