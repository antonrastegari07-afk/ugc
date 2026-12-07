	-- 2) commence à bouger → retrait après MoveGrace
	task.spawn(function()
		while not removed and char.Parent and hum.Health > 0 do
			if hum.MoveDirection.Magnitude > 0.05 then
				task.wait(CONFIG.MoveGrace)
				remove()
				return
			end
			task.wait(0.05)
		end
	end)
