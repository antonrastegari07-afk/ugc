local function autoEquip(char, hum)
	local bp = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 5)
	if not bp then return end
	local done, queued = false, false
	local conn
	local function finish()
		done = true
		if conn then conn:Disconnect(); conn = nil end
	end
	local function try()
		if done then return end
		if player.Character ~= char or not char.Parent or hum.Health <= 0
			or player:GetAttribute("InArena") ~= true then finish() return end
		if char:FindFirstChildOfClass("Tool") then finish() return end   -- tu as déjà choisi une arme
		local t = pickTool(bp)
		if not t then return end                                        -- les armes ne sont pas encore là
		finish()
		pcall(function() hum:EquipTool(t) end)
	end
	local function soon()
		if queued or done then return end
		queued = true
		task.delay(SETTLE, function() queued = false; try() end)
	end
	conn = bp.ChildAdded:Connect(soon)
	soon()
	task.delay(EQUIP_TIMEOUT, finish)
end

