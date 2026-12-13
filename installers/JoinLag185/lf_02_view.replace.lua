-- [JoinLag185] ⚡ lignes construites par pages : seulement ce qui se voit (+ une marge),
--   la suite se construit quand tu scrolles vers le bas (avant : les 50 lignes d'un coup, ×2 boards).
local function lfPage(scroll)
	local h = scroll.Parent and scroll.AbsoluteWindowSize.Y or 0
	if h <= 0 then return 12 end
	return math.max(math.ceil(h / (CFG.entryHeight + 12)) + 4, 10)
end

function View.new(scroll, msgLbl, footerLbl)
	local self = setmetatable({ scroll = scroll, msg = msgLbl, footer = footerLbl, byId = {}, loaded = false,
		want = 0, built = 0, total = 0 }, View)
	-- [JoinLag185] presque en bas → une page de plus
	scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function() self:more() end)
	return self
end

function View:sync(list)
	if not self.scroll.Parent then return end
	self.list = list
	local keep, firstLoad = {}, not self.loaded
	local total = math.min(#list, CFG.maxShown)
	local n = math.min(total, math.max(self.want, lfPage(self.scroll)))   -- [JoinLag185]
	local firstNew = nil
	for i = 1, n do
		local item = list[i]
		keep[item.id] = true
		local E = self.byId[item.id]
		if not E then
			E = buildEntry(self.scroll, item)
			self.byId[item.id] = E
			E.holder.LayoutOrder = i
			applyStyle(E)
			if firstLoad or self.extending then
				firstNew = firstNew or i
				playIntro(E, i - firstNew + 1)   -- [JoinLag185] une page ajoutée apparaît tout de suite
			else
				playNew(E)
			end
		end
		E.holder.LayoutOrder = i
	end
	-- [JoinLag185] une ligne simplement poussée sous la page (toujours dans le fil) part sans animation
	local pushed = {}
	for i = n + 1, total do pushed[list[i].id] = true end
	for id, E in pairs(self.byId) do
		if not keep[id] then
			self.byId[id] = nil
			removeEntry(E, not firstLoad and not pushed[id])
		end
	end
	self.built, self.total = n, total
	self.loaded = true
	self.msg.Visible = (total == 0)
	-- le texte n'apparaît que quand la liste est pleine ET entièrement affichée
	if self.footer then self.footer.Visible = (total >= CFG.maxShown and n >= total) end
	if n < total then self:kick() end
end

-- [JoinLag185] presque en bas de la liste et il reste des redeems à afficher → une page de plus
function View:more()
	local sc = self.scroll
	if not self.list or not sc.Parent then return end
	if self.built >= self.total then return end
	local win = sc.AbsoluteWindowSize.Y
	if win <= 0 then return end
	local left = sc.AbsoluteCanvasSize.Y - (sc.CanvasPosition.Y + win)
	if left > (CFG.entryHeight + 12) * 3 then return end
	self.want = self.built + lfPage(sc)
	self.extending = true
	self:sync(self.list)
	self.extending = false
end

-- [JoinLag185] revérifie juste après la mise en page
function View:kick()
	if self.kicking then return end
	self.kicking = true
	task.delay(0.25, function()
		self.kicking = false
		self:more()
	end)
end

