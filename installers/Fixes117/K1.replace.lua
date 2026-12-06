		setHidden(char, false)
		-- [Fixes117] 👀 1re personne → lock SANS arme : la caméra de Roblox avait rendu le perso
		--   invisible (vue dans la tête) et ne le réaffiche plus une fois la caméra reprise ici.
		--   On le réaffiche (vérifié 2 fois par seconde : accessoires ajoutés, réapparition…).
		if not saved.shownAt or os.clock() - saved.shownAt > 0.5 then
			saved.shownAt = os.clock()
			for _, d in ipairs(char:GetDescendants()) do
				if (d:IsA("BasePart") or d:IsA("Decal")) and d.LocalTransparencyModifier > 0 then
					d.LocalTransparencyModifier = 0
				end
			end
		end
		local charPos = root.Position + Vector3.new(0, CAM_HEIGHT, 0)
