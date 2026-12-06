			-- (inspection retirée : la touche V ne fait plus rien)
			-- [NewGunsAnim v3] … sauf sur les 3 armes ANIMÉES (Honey Badger, Barrett, Mk47) : V = inspection
			if not IsMobile and input.KeyCode==Enum.KeyCode.V and Extra.GA then task.spawn(Extra.playInspect) end
