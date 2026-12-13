	-- [AntiLag184] ⚡ LAG PVP : avant, CHAQUE balle qui touche détruisait puis recréait le tag « creator »
	--   (+ son « icon ») → 3 objets envoyés à tous les joueurs par balle. Maintenant, si le même tireur
	--   retouche la même cible, on garde le tag et on prolonge juste sa durée (3 s après la dernière touche,
	--   comme avant). Les scripts de kill (quêtes, events, combat) lisent toujours le même tag.
	local alTagUntil = setmetatable({}, { __mode = "k" })
	local function tagHumanoid(hum, player)
		local cur = hum:FindFirstChild("creator")
		if cur and alTagUntil[cur] and cur.Value == player then
			alTagUntil[cur] = os.clock() + 3
			return
		end
		while hum:FindFirstChild("creator") do hum.creator:Destroy() end
		local tag = Instance.new("ObjectValue"); tag.Name="creator"; tag.Value=player
		local icon = Instance.new("StringValue"); icon.Name="icon"; icon.Value=IconURL; icon.Parent=tag
		tag.Parent=hum
		alTagUntil[tag] = os.clock() + 3
		local function expire()
			if tag.Parent == nil then return end
			local left = (alTagUntil[tag] or 0) - os.clock()
			if left > 0.05 then task.delay(left, expire) else tag:Destroy() end
		end
		task.delay(3, expire)
	end
