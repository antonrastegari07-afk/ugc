-- 🛡️ [Audit v1] anti-spam / anti-lag : 1 essai toutes les 0,7 s, ID valide, 25 accessoires max,
--    et chaque asset chargé une seule fois par serveur (moins d'appels web).
Players.PlayerRemoving:Connect(function(p) tryLast[p.UserId] = nil end)
equipAccessoryEvent.OnServerEvent:Connect(function(player, accessoryId)
	do
		local t = os.clock()
		if tryLast[player.UserId] and t - tryLast[player.UserId] < 0.7 then return end
		tryLast[player.UserId] = t
		if accessoryId ~= "REMOVE_ALL" then
			if typeof(accessoryId) ~= "number" or accessoryId ~= accessoryId or accessoryId < 1 or accessoryId > 1e15
				or accessoryId ~= math.floor(accessoryId) then return end
			local ch = player.Character
			if ch then
				local n = 0
				for _, c in ipairs(ch:GetChildren()) do if c:IsA("Accessory") then n += 1 end end
				if n >= 25 then return end
			end
			if tryCache[accessoryId] == false then return end   -- déjà vu : pas un accessoire
		end
	end

