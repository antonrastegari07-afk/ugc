	-- [Perf152] ⚡ AVANT : CHAQUE objet d'interface créé ou retiré (popup de dégâts, hit marker, ligne de chat,
	--   effet de pièce…) relançait le recalcul COMPLET de toutes les fenêtres à l'image suivante → en PvP,
	--   presque à chaque image. MAINTENANT, quand aucune fenêtre n'est ouverte, on ne recalcule que si
	--   l'objet compte vraiment : une ScreenGui, un maillon du chemin d'une fenêtre (Path), ou un objet suivi.
	--   Fenêtre ouverte → comportement exact d'avant (tout ajout recalcule, pour cacher tout de suite).
	local relevant = {}
	for _, def in ipairs(config.Menus or {}) do
		for _, name in ipairs(def.Path or {}) do relevant[name] = true end
	end
	local function dirty(object)
		if self.active or not object or object:IsA("LayerCollector") or relevant[object.Name] or self.fields[object] then
			self.structureDirty = true
		end
	end
	table.insert(self.connections, playerGui.DescendantAdded:Connect(function(object)
		self:_trackScreen(object)
		dirty(object)
	end))
	table.insert(self.connections, playerGui.DescendantRemoving:Connect(dirty))