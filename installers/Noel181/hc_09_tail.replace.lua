	if armed then
		-- [N181] armé en l'air : on attend le sol (vérifié en continu, même sur une pente)
		cancelArmed = cancel
		table.insert(conns, hum.StateChanged:Connect(function(_, new)
			if new == Enum.HumanoidStateType.Seated or new == Enum.HumanoidStateType.Swimming
				or new == Enum.HumanoidStateType.Climbing or new == Enum.HumanoidStateType.Dead then cancel() end
		end))
		task.spawn(function()
			while not done do
				task.wait(0.05)
				if done then break end
				if not hrp.Parent or hum.Health <= 0 or hum.Sit or os.clock() - t0 > (B.AirArmMax or 8) then cancel()
				elseif onFloor(hum) then slam() end
			end
		end)
	else
		if not tr and inAir then task.delay((B.SlamDelay or 0.8) / 1.35, slam) end
		task.delay((B.SlamDelay or 0.8) + 0.9, slam)        -- filet de sécurité (chute très longue, plafond, etc.)
	end
