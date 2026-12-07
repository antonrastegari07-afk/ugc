				fp = IsActuallyFirstPerson,
				-- [Fixes120] mêmes mouvements que les autres armes (saut, atterrissage, strafe, slide),
				-- calculés par CE contrôleur à chaque image → l'animateur les ajoute par-dessus ses animations
				motion = function()
					local mo = Extra.gaMotion or {}
					Extra.gaMotion = mo
					mo.w, mo.r, mo.l, mo.z = Extra.mvW, Extra.mvR, Extra.mvL, Extra.mvZ
					local s = Extra.slideLean
					mo.slide = (s and s.weight and s.angle) and (s.angle * s.weight) or 0
					return mo
				end,
