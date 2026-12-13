	-- [JoinLag185] ⚡ seulement les lignes visibles (+ une marge) ; la suite se construit en scrollant
	local target   = math.min(n, math.max(self._want or 0, #self.entries, lazyPage(self)))
	local firstNew = nil
	for i = 1, target do
		local E = self.entries[i]
		-- vue filtrée (FRIENDS) : on garde la VRAIE place du joueur dans le classement
		local rank = (self.useDataRank and tonumber(list[i].rank)) or i
		if not E then
			E = buildEntry(cfg, self.scroll, i)
			self.entries[i] = E
			applyEntry(E, rank, list[i])
			firstNew = firstNew or i
			playIntro(E, i - firstNew + 1)   -- B4 + [JoinLag185] : une page ajoutée apparaît tout de suite
		else
			applyEntry(E, rank, list[i]) -- refresh silencieux, aucun flash
		end
	end

	for i = #self.entries, n + 1, -1 do
		self.entries[i].holder:Destroy()
		self.entries[i] = nil
	end

	-- [JoinLag185] écoute du scroll (une fois par vue) + vérification après la mise en page
	if not self._lazyConn and self.scroll then
		self._lazyConn = self.scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
			self:_lazyMore()
		end)
	end
	if #self.entries < n then self:_lazyKick() end
end
