					-- [SettingsPerf167] on n'écrit que si la valeur change (avant : réécrit sur chaque pièce de
					--   chaque joueur toutes les 0,4 s → le moteur refaisait le travail de rendu à chaque fois)
					if hide then
						if d.LocalTransparencyModifier ~= 1 then d.LocalTransparencyModifier = 1 end
						P.hid[d] = true
					elseif P.hid[d] then
						if d.LocalTransparencyModifier ~= 0 then d.LocalTransparencyModifier = 0 end
						P.hid[d] = nil
					end