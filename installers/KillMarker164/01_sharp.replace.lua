	-- [KillMarker164] plus NET : plus de lueur floue (elle cachait la cible), anneaux fins et rapides,
	--   le premier part de plus petit pour qu'on lise bien « kill » au centre du viseur.
	local r1, s1 = circle(S*0.45, col, 0, 2)
	TweenService:Create(r1, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		{ Size=UDim2.fromOffset(S*1.7,S*1.7) }):Play()
	TweenService:Create(s1, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency=1 }):Play()
	task.delay(0.05, function()
		if not root.Parent then return end
		local r2, s2 = circle(S*0.35, Color3.new(1,1,1), 0.1, 1.5)
		TweenService:Create(r2, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Size=UDim2.fromOffset(S*1.3,S*1.3) }):Play()
		TweenService:Create(s2, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency=1 }):Play()
	end)
	-- [KillMarker164] pas d'image réglée → pas d'icône (avant : une image vide restait 1,2 s pour rien)
	if (KM.Image or "") == "" then
		Debris:AddItem(root, 0.5)
		return
	end
	-- 3) icône