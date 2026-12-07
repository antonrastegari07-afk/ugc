	-- [Fixes134] 🎮 commandes de jeu (boutons PvP…) : jamais des notifications
	self.controlNames = {}
	for _, name in ipairs(config.ControlScreenGuis or {}) do self.controlNames[name] = true end
	self.notifNames = {}