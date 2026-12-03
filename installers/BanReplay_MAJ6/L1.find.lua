
		-- caméra libre : glisser pour tourner, molette pour zoomer
		table.insert(conns, UserInputService.InputChanged:Connect(function(input, gp)
			if camMode ~= "free" or dragging then return end
			if input.UserInputType == Enum.UserInputType.MouseWheel then
				orbitDist = math.clamp(orbitDist - input.Position.Z * 2, 4, 80)
			elseif (input.UserInputType == Enum.UserInputType.MouseMovement and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
				or (input.UserInputType == Enum.UserInputType.Touch and not gp) then
				orbitYaw -= input.Delta.X * 0.01
				orbitPitch = math.clamp(orbitPitch - input.Delta.Y * 0.01, math.rad(-80), math.rad(80))
			end
		end))
