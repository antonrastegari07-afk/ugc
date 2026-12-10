				-- [ReloadSafe152] posé sur le vrai sol du checkpoint (avant : centre + 3, parfois dans le décor)
				if _G.SafeTeleportToPart then _G.SafeTeleportToPart(char, target)
				else _G.SafeTeleport(char, target.CFrame * CFrame.new(0, 3, 0)) end