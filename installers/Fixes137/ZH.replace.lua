-- [Fixes137] mise en main IMMÉDIATE (avant : 0,3 s après + animation de sortie → bizarre) :
--   dès que l'arme choisie est dans le sac ET prête (attribut LOCAL « WCReady » posé par le
--   WeaponController quand ses scripts écoutent « Equipped »), donc en 1 à 2 images.
--   « SpawnEquipAt » (local) dit à l'animateur que l'arme est déjà sortie : pas d'animation de sortie.
local function autoEquip(char, hum)
	local bp = player:FindFirstChildOfClass("Backpack") or player:WaitForChild("Backpack", 5)
	if not bp then return end
	local t0 = os.clock()
	local done = false
	local conns = {}
	local target = nil
	local function finish()
		done = true
		for _, c in ipairs(conns) do c:Disconnect() end
		table.clear(conns)
	end
	local function valid()
		return player.Character == char and char.Parent ~= nil and hum.Health > 0
			and player:GetAttribute("InArena") == true
	end
	local function equip(t)
		if done then return end
		finish()
		if not valid() or char:FindFirstChildOfClass("Tool") or t.Parent ~= bp then return end
		pcall(function()
			t:SetAttribute("SpawnEquipAt", workspace:GetServerTimeNow())
			hum:EquipTool(t)
		end)
		task.delay(3, function() pcall(function() t:SetAttribute("SpawnEquipAt", nil) end) end)
	end
	local function whenReady(t)
		if t:GetAttribute("WCReady") == true then equip(t) return end
		table.insert(conns, t:GetAttributeChangedSignal("WCReady"):Connect(function()
			if t:GetAttribute("WCReady") == true then equip(t) end
		end))
		task.delay(READY_WAIT, function() if target == t then equip(t) end end)
	end
	local function try()
		if done or target then return end
		if not valid() or char:FindFirstChildOfClass("Tool") then finish() return end
		local t = deathTool and bp:FindFirstChild(deathTool)
		if t and not t:IsA("Tool") then t = nil end
		if not t then
			-- l'arme de ta mort n'est pas (encore) dans le sac : on lui laisse MISSING_WAIT, puis 1re arme
			if deathTool and os.clock() - t0 < MISSING_WAIT then return end
			t = pickTool(bp)
		end
		if not t then return end
		target = t
		whenReady(t)
	end
	table.insert(conns, bp.ChildAdded:Connect(function() task.defer(try) end))
	try()
	if deathTool then task.delay(MISSING_WAIT + 0.05, try) end
	task.delay(EQUIP_TIMEOUT, finish)
end

