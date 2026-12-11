		local function best(dy)
			local a, b = room(minY * u + dy, maxY * u + dy)
			local pick, pk, pg
			for _, cfg in ipairs(configs) do
				local k, gsc = solve(cfg, a, b)
				-- on garde la disposition d'origine (roulette à droite) tant qu'elle tient aussi bien
				if not pick or k > pk + 0.01 or (math.abs(k - pk) <= 0.01 and gsc > pg + 0.05) then pick, pk, pg = cfg, k, gsc end
			end
			return pick, pk, pg, a, b
		end
		local dy = topFor(1)
		local cfg, k, gsc, a, b = best(dy)
		dy = topFor(k)
		if k < (g.minScale or 0.75) then
			-- vraiment pas la place à côté des boutons du haut : on passe JUSTE EN DESSOUS
			local below = 0
			for _, r in ipairs(topButtonRects(VW, VH)) do below = math.max(below, r.y1) end
			dy = below + HL.TopGap - visTop * u
			cfg, k, gsc, a, b = best(dy)
			k = math.max(k, 0.5)
			dy = below + HL.TopGap - visTop * u * k
		end