		local start = btn.BackgroundTransparency
		applying[btn] = true; btn.BackgroundTransparency = 1; applying[btn] = nil
		paintState(btn, start)
		-- [Fixes136] doigt posé = look « appuyé » (seulement un VRAI appui, pas un doigt qui glisse dessus)
		btn.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch or held[btn] then return end
			if Shared.IsFreshTouch and not Shared.IsFreshTouch(input) then return end
			held[btn] = input; paintState(btn)
		end)
