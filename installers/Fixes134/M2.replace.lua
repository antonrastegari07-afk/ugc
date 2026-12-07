function Engine:_lateAllowed(gui)
	if self.controlNames and self.controlNames[gui.Name] then return false end  -- [Fixes134]
