			-- [Fixes136] seulement un doigt POSÉ sur le bouton (pas un doigt qui glisse dessus)
			local okSlide = setmetatable({}, { __mode = "k" })
			slideBtn.Activated:Connect(function(io)
				if typeof(io) == "Instance" and io.UserInputType == Enum.UserInputType.Touch
					and WeaponSharedState.IsFreshTouch and not okSlide[io] then return end
				if typeof(io) == "Instance" then okSlide[io] = nil end
				WeaponMechanics._tryStartSlide()
			end)
			-- 🆕 bouton maintenu : slide automatique à l'atterrissage
			slideBtn.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.Touch
					or input.UserInputType == Enum.UserInputType.MouseButton1 then
					if input.UserInputType == Enum.UserInputType.Touch and WeaponSharedState.IsFreshTouch
						and not WeaponSharedState.IsFreshTouch(input) then return end   -- [Fixes136]
					okSlide[input] = true
					slideTouch = input; slideKeyHeld = true
