refreshUI()
task.defer(function() if srRequest then pcall(function() srRequest:FireServer() end) end end)
-- [StreakUI v7] encore « loading… » ? on redemande sa streak au serveur toutes les 5 s (2 min max)
task.spawn(function()
	for _ = 1, 24 do
		task.wait(5)
		if player:GetAttribute("FlameStreak") ~= nil then return end
		if srRequest then pcall(function() srRequest:FireServer() end) end
	end
end)
