			if aRoot and tRoot and (aRoot.Position - tRoot.Position).Magnitude > cfg.Range + 50 then return end
			-- [AntiLag184] 🚀 ARME À EXPLOSION (RPG) : un dégât doit venir d'une roquette VRAIMENT tirée par
			--   cette arme (≤ 12 s) et la cible doit être près de sa trajectoire (rayon d'explosion + 60 studs
			--   de marge pour le lag). Avant, un tricheur pouvait envoyer des dégâts de RPG à tout le serveur
			--   sans tirer. Un vrai tir n'est jamais bloqué (la roquette touche forcément sur sa ligne).
			if isExplosive then
				local tp = tRoot and tRoot.Position
				if not tp and hum.Parent and hum.Parent:IsA("Model") then tp = hum.Parent:GetPivot().Position end
				if not tp then return end
				local nowR, okShot = os.clock(), false
				for _, s in ipairs(alShots) do
					if nowR - s.t <= 12 and s.n < 20 and segDist(tp, s.p, s.p + s.d * (cfg.Range + 100)) <= s.r then
						s.n += 1
						okShot = true
						break
					end
				end
				if not okShot then return end
			end
