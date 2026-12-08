-- [Fixes141] « want » = l'arme voulue (celle de ta mort, ou ta DERNIÈRE arme en arrivant en PvP).
--   Absente de ton inventaire → la 1re arme (ordre de la hotbar).
--   Si le serveur REDONNE les armes juste après (streak, VIP : il détruit puis recrée les armes),
--   l'arme mise en main disparaît : on recommence avec la même règle (2 fois max, seulement dans les
--   REGIVE_WINDOW s et si tu n'as rien repris toi-même). Rien que des événements, aucune boucle.
local function autoEquip(char, hum, want, retries)
	retries = retries or 2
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
		local ok = pcall(function()
			t:SetAttribute("SpawnEquipAt", workspace:GetServerTimeNow())
			hum:EquipTool(t)
		end)
		task.delay(3, function() pcall(function() t:SetAttribute("SpawnEquipAt", nil) end) end)
		if ok and retries > 0 then   -- [Fixes141] arme détruite par une redistribution juste après
			local name, stop = t.Name, os.clock() + REGIVE_WINDOW
			local c
			c = t.AncestryChanged:Connect(function()
				if t.Parent ~= nil then return end
				c:Disconnect()
				if os.clock() > stop then return end
				task.defer(function()
					if valid() and not char:FindFirstChildOfClass("Tool") then
						autoEquip(char, hum, name, retries - 1)
					end
				end)
			end)
			task.delay(REGIVE_WINDOW, function() if c.Connected then c:Disconnect() end end)
		end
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
		local t = want and bp:FindFirstChild(want)
		if t and not t:IsA("Tool") then t = nil end
		if not t then
			-- l'arme de ta mort n'est pas (encore) dans le sac : on lui laisse MISSING_WAIT, puis 1re arme
			if want and os.clock() - t0 < MISSING_WAIT then return end
			t = pickTool(bp)
		end
		if not t then return end
		target = t
		whenReady(t)
	end
	table.insert(conns, bp.ChildAdded:Connect(function() task.defer(try) end))
	try()
	if want then task.delay(MISSING_WAIT + 0.05, try) end
	task.delay(EQUIP_TIMEOUT, finish)
end
