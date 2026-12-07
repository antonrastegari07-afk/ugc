			sprintBtn = makeBtn(cfg.Mobile.SprintButton, "SprintButton")
			-- [Fixes136] seulement un doigt POSÉ sur le bouton (pas un doigt qui glisse dessus en tournant la caméra)
			local okSprint = setmetatable({}, { __mode = "k" })
			sprintBtn.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.Touch and WeaponSharedState.IsFreshTouch
					and WeaponSharedState.IsFreshTouch(input) then okSprint[input] = true end
			end)
			sprintBtn.Activated:Connect(function(io)
				if typeof(io) == "Instance" and io.UserInputType == Enum.UserInputType.Touch
					and WeaponSharedState.IsFreshTouch and not okSprint[io] then return end
				if typeof(io) == "Instance" then okSprint[io] = nil end
				toggleSprintLock()
			end)
