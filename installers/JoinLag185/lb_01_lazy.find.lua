function ListView:showEmpty(text)
	for i = #self.entries, 1, -1 do
		self.entries[i].holder:Destroy()
		self.entries[i] = nil
	end
	self:_message(text or "No data yet...")
end
