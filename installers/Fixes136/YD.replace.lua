	-- 2) commence à bouger → retrait après MoveGrace
	-- [Fixes136] plus de boucle : on écoute le premier mouvement (MoveDirection + Running), une fois
	local moving = false
	local function startedMoving()
		if moving or removed then return end
		moving = true
		task.delay(CONFIG.MoveGrace, remove)
	end
	table.insert(conns, hum:GetPropertyChangedSignal("MoveDirection"):Connect(function()
		if hum.MoveDirection.Magnitude > 0.05 then startedMoving() end
	end))
	table.insert(conns, hum.Running:Connect(function(speed)
		if speed > 1 then startedMoving() end
	end))
	if hum.MoveDirection.Magnitude > 0.05 then startedMoving() end

	-- [Fixes136] 5) il TIRE → WeaponServer met SpawnShielded à false → on enlève aussi le ForceField
	table.insert(conns, char:GetAttributeChangedSignal("SpawnShielded"):Connect(function()
		if char:GetAttribute("SpawnShielded") ~= true then remove() end
	end))
