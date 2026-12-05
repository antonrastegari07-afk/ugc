local function onPlayerAdded(player)
	-- [StreakUI v2] objets permanents redonnés après chaque réapparition (après GamepassTools)
	player.CharacterAdded:Connect(function()
		task.delay(3.5, function()
			if player.Parent and _G.StreakPermSync then _G.StreakPermSync(player) end
		end)
	end)
	task.spawn(function()
