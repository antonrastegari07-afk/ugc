	local function dirty() self.structureDirty = true end
	table.insert(self.connections, playerGui.DescendantAdded:Connect(function(object)
		self:_trackScreen(object)
		dirty()
	end))
	table.insert(self.connections, playerGui.DescendantRemoving:Connect(dirty))