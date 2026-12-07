			slideBtn.Activated:Connect(function() WeaponMechanics._tryStartSlide() end)
			-- 🆕 bouton maintenu : slide automatique à l'atterrissage
			slideBtn.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.Touch
					or input.UserInputType == Enum.UserInputType.MouseButton1 then
					slideTouch = input; slideKeyHeld = true
