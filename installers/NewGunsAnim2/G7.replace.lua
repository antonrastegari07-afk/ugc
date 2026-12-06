				if AmmoInClip == 0 and not Reloading then
					if Extra.GA and SpareAmmo <= 0 then pcall(Extra.GA.dry) end   -- [NewGunsAnim v2] clic à vide
					task.spawn(Reload)
				end
