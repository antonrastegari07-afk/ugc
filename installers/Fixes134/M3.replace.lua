function Engine:_isNotifName(gui)
	local name = gui.Name
	if self.controlNames and self.controlNames[name] then return false end  -- [Fixes134]
