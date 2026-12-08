			e.rimS.Transparency = 1 - (1 - SCOPE.Rim) * a
			-- [Fixes149] « clignement » : le verre passe au NOIR pendant que l'œil arrive dans la lunette (et quand
			--   il en repart). La caméra change de place SOUS ce noir → plus aucun saut de vue visible.
			local cov = (a < 0.3 and a / 0.3) or (a <= 0.55 and 1) or (1 - a) / 0.45
			e.cover.BackgroundTransparency = 1 - math.clamp(cov, 0, 1)
