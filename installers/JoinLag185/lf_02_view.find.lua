function View.new(scroll, msgLbl, footerLbl)
	return setmetatable({ scroll = scroll, msg = msgLbl, footer = footerLbl, byId = {}, loaded = false }, View)
end

function View:sync(list)
	if not self.scroll.Parent then return end
	local keep, firstLoad = {}, not self.loaded
	local n = math.min(#list, CFG.maxShown)
	for i = 1, n do
		local item = list[i]
		keep[item.id] = true
		local E = self.byId[item.id]
		if not E then
			E = buildEntry(self.scroll, item)
			self.byId[item.id] = E
			E.holder.LayoutOrder = i
			applyStyle(E)
			if firstLoad then playIntro(E, i) else playNew(E) end
		end
		E.holder.LayoutOrder = i
		-- toutes les lignes gardent la même luminosité (plus de fondu vers le bas)
		E.dim.BackgroundTransparency = 1
	end
	for id, E in pairs(self.byId) do
		if not keep[id] then
			self.byId[id] = nil
			removeEntry(E, not firstLoad)
		end
	end
	self.loaded = true
	self.msg.Visible = (n == 0)
	-- le texte n'apparaît que quand la liste est pleine (20 redeems)
	if self.footer then self.footer.Visible = (n >= CFG.maxShown) end
end

