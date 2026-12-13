		-- [ShopLag186] gardé dans gradTweens186 : joué seulement si le shop est ouvert, retiré quand le dégradé est détruit
		local tw186 = TweenService:Create(g,
			TweenInfo.new(17, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false, 0),
			{Rotation = 360})
		gradTweens186[tw186] = true
		g.Destroying:Connect(function()
			gradTweens186[tw186] = nil
			tw186:Cancel()
		end)
		if ShopFrame.Visible then tw186:Play() end
