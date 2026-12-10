		-- [Perf152] texte et dégradé changés SEULEMENT quand ils changent (avant : à chaque image,
		--   pour tous les joueurs, même dans l'obby → un nouveau dégradé recréé 60 fois par seconde)
		local pillText = "Next Map in : " .. fmt(remain)
		if pillLabel.Text ~= pillText then pillLabel.Text = pillText end
		-- les 10 dernières secondes : la pastille passe au rouge
		local hot = remain <= 10
		if pillFill:GetAttribute("PerfHot") ~= hot then
			pillFill:SetAttribute("PerfHot", hot)
			pillFill.Color = hot and ColorSequence.new(Color3.fromRGB(255, 110, 100), Color3.fromRGB(212, 36, 44))
				or ColorSequence.new(BLUE_HI, BLUE_LO)
		end