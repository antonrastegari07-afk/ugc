	for i = 1, n do
		local E = self.entries[i]
		-- vue filtrée (FRIENDS) : on garde la VRAIE place du joueur dans le classement
		local rank = (self.useDataRank and tonumber(list[i].rank)) or i
		if not E then
			E = buildEntry(cfg, self.scroll, i)
			self.entries[i] = E
			applyEntry(E, rank, list[i])
			playIntro(E, i)              -- B4 : seulement les nouvelles entries
		else
			applyEntry(E, rank, list[i]) -- refresh silencieux, aucun flash
		end
	end

	for i = #self.entries, n + 1, -1 do
		self.entries[i].holder:Destroy()
		self.entries[i] = nil
	end
end
