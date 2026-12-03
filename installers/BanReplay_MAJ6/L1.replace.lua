		-- caméra libre : clic droit OU clic gauche dans le décor (ou doigt) + glisser pour
		-- tourner, molette pour zoomer.  [BanReplay v6] mouvement calculé à la main :
		-- fiable en caméra Scriptable (la souris n'y est plus bloquée par Roblox).
		local rotInput, rotLast = nil, nil
		table.insert(conns, UserInputService.InputBegan:Connect(function(input, gp)
			if camMode ~= "free" or dragging or rotInput then return end
			local t = input.UserInputType
			if t == Enum.UserInputType.MouseButton2 or ((t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch) and not gp) then
				rotInput, rotLast = input, Vector2.new(input.Position.X, input.Position.Y)
			end
		end))
		table.insert(conns, UserInputService.InputChanged:Connect(function(input)
			if camMode ~= "free" or dragging then return end
			local t = input.UserInputType
			if t == Enum.UserInputType.MouseWheel then
				orbitDist = math.clamp(orbitDist - input.Position.Z * 2, 4, 80)
				return
			end
			if not rotInput then return end
			local isTouch = rotInput.UserInputType == Enum.UserInputType.Touch
			if isTouch and input ~= rotInput then return end
			if not isTouch and t ~= Enum.UserInputType.MouseMovement then return end
			local p = Vector2.new(input.Position.X, input.Position.Y)
			local d = p - rotLast
			if not isTouch and UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
				d = Vector2.new(input.Delta.X, input.Delta.Y)   -- souris bloquée (shift lock…)
			end
			rotLast = p
			orbitYaw -= d.X * 0.01
			orbitPitch = math.clamp(orbitPitch - d.Y * 0.01, math.rad(-80), math.rad(80))
		end))
		table.insert(conns, UserInputService.InputEnded:Connect(function(input)
			if not rotInput then return end
			if input == rotInput or (rotInput.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType == rotInput.UserInputType) then
				rotInput, rotLast = nil, nil
			end
		end))
