	if killer and inArena then
		local uid = killer.UserId
		local now = os.clock()
		-- [KillHeal164] soin du tueur : +75 PV (jamais au-dessus du max), seulement s'il est encore en vie.
		--   Décidé ici (serveur) ; le client affiche juste le contour vert + le son.
		if kHum and kHum.Parent and kHum.Health > 0 and killer:GetAttribute("InArena") == true then
			local before = kHum.Health
			kHum.Health = math.min(kHum.MaxHealth, before + 75)
			if kHum.Health > before then CombatEvent:FireClient(killer, "KillHeal", math.floor(kHum.Health - before + 0.5)) end
		end
