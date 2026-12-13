-- [JoinLag185] ⚡ LIGNES CONSTRUITES PAR PAGES
--   Avant : chaque board construisait ses 100 lignes d'un coup (~50 éléments par ligne),
--   et il y a 12 boards → ~60 000 éléments d'interface à l'arrivée = gros freeze.
--   Maintenant : seulement les lignes visibles (+ une marge), la suite se construit
--   quand tu scrolles vers le bas. Les lignes déjà construites sont réutilisées.
local function lazyPage(view)
	local sc = view.scroll
	local h = (sc and sc.Parent and sc.AbsoluteWindowSize.Y) or 0
	if h <= 0 then return 20 end
	local rowH = (tonumber(view.cfg.entryHeight) or 68) + 8
	return math.max(math.ceil(h / rowH) + 4, 12)
end

-- presque en bas de la liste et il reste des lignes à construire → une page de plus
function ListView:_lazyMore()
	local list, sc = self.lastList, self.scroll
	if not list or not sc or not sc.Parent then return end
	local n = math.min(#list, self.cfg.topSize + (tonumber(list.extra) or 0))
	local built = #self.entries
	if built >= n then return end
	local win = sc.AbsoluteWindowSize.Y
	if win <= 0 then return end   -- panneau pas encore affiché : on attend
	local last = self.entries[built]
	local rowH = (last and last.holder.Parent and last.holder.AbsoluteSize.Y or 0)
	if rowH <= 0 then rowH = (tonumber(self.cfg.entryHeight) or 68) end
	local left = sc.AbsoluteCanvasSize.Y - (sc.CanvasPosition.Y + win)
	if left > (rowH + 8) * 3 then return end
	self._want = built + lazyPage(self)
	self:render(list)
end

-- revérifie juste après la mise en page (la taille du canvas se met à jour un peu après)
function ListView:_lazyKick()
	if self._lazyPending then return end
	self._lazyPending = true
	task.delay(0.25, function()
		self._lazyPending = false
		self:_lazyMore()
	end)
end

-- construit les lignes jusqu'à celle de ce joueur (FIND ME) ; true si quelque chose a été construit
function ListView:ensureUser(userId)
	local list = self.lastList
	if not list or not userId then return false end
	local n = math.min(#list, self.cfg.topSize + (tonumber(list.extra) or 0))
	for i = #self.entries + 1, n do
		local d = list[i]
		if type(d) == "table" and d.userId == userId then
			self._want = math.max(self._want or 0, i + 2)
			self:render(list)
			return #self.entries >= i
		end
	end
	return false
end

function ListView:showEmpty(text)
	for i = #self.entries, 1, -1 do
		self.entries[i].holder:Destroy()
		self.entries[i] = nil
	end
	self._want = nil   -- [JoinLag185]
	self:_message(text or "No data yet...")
end
