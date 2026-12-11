		-- [HudTop168] le bloc RESTE TOUJOURS EN HAUT (avant : il passait sous les boutons du haut).
		--   S'il manque de place : 1) il peut se décaler un peu du centre, vers le côté libre ;
		--   2) How To Play devient un rond « ? » ; 3) la série devient un rond (icône seule) ;
		--   4) en dernier recours seulement, il rétrécit juste ce qu'il faut.
		local function solveFree(cfg, a, b)
			local avail = (b - a) / u
			local wL, gL = extent(cfg.L)
			local wR, gR = extent(cfg.R)
			local fixed, gaps = wL + wR, gL + gR
			local gsc = 1
			if gaps > 0 and fixed + gaps > avail then gsc = math.clamp((avail - fixed) / gaps, GMIN, 1) end
			local k = math.clamp(avail / (fixed + gaps * gsc), 0.05, 1)
			local lo, hi = a + (wL + gL * gsc) * u * k, b - (wR + gR * gsc) * u * k
			local cx = (lo <= hi) and math.clamp(VW / 2, lo, hi) or (lo + hi) / 2
			return k, gsc, cx
		end
		-- même zone libre que room(), mais SANS la limite au milieu de l'écran (sur PC, les boutons
		-- du haut à gauche peuvent dépasser le milieu d'une petite fenêtre)
		local function roomFree(top, bottom)
			local a, b = margin, VW - margin
			if g.avoidTopButtons then
				for _, r in ipairs(topButtonRects(VW, VH)) do
					if r.y1 > top - 2 and r.y0 < bottom + 2 then
						if (r.x0 + r.x1) / 2 < VW / 2 then a = math.max(a, r.x1 + HL.TopGap)
						else b = math.min(b, r.x0 - HL.TopGap) end
					end
				end
			end
			return a, b
		end
		local function best(dy)
			local a, b = room(minY * u + dy, maxY * u + dy)
			local fa, fb = roomFree(minY * u + dy, maxY * u + dy)
			local pick, pk, pg, pcx, pcen
			for _, cfg in ipairs(configs) do
				local k, gsc = solve(cfg, a, b)
				if fa > a + 0.5 or fb < b - 0.5 then k = 0.05 end   -- un bouton dépasse le milieu : centré impossible
				local cx, cen = VW / 2, true
				local k2, g2, cx2 = 0.05, gsc, VW / 2
				if fb > fa then k2, g2, cx2 = solveFree(cfg, fa, fb) end
				if k2 > k + 0.01 then k, gsc, cx, cen = k2, g2, cx2, false end
				-- d'abord la plus grande taille, puis centré, puis la disposition d'origine (roulette à droite)
				local better = not pick or k > pk + 0.01
					or (math.abs(k - pk) <= 0.01 and ((cen and not pcen) or (cen == pcen and gsc > pg + 0.05)))
				if better then pick, pk, pg, pcx, pcen = cfg, k, gsc, cx, cen end
			end
			return pick, pk, pg, a, b, pcx
		end
		HT.screen(VW, VH)
		local dy = topFor(1)
		local cfg, k, gsc, a, b, cx = best(dy)
		dy = topFor(k)
		HT.after(k, g.minScale or 0.75)
		if k < 0.5 and HT.maxed() then
			-- VRAIMENT impossible en haut, même avec les boutons ronds (ex. téléphone tenu en portrait) :
			-- seulement dans ce cas, juste sous les boutons du haut
			local below = 0
			for _, r in ipairs(topButtonRects(VW, VH)) do below = math.max(below, r.y1) end
			dy = below + HL.TopGap - visTop * u
			cfg, k, gsc, a, b, cx = best(dy)
			k = math.max(k, 0.5)
			dy = below + HL.TopGap - visTop * u * k
		end