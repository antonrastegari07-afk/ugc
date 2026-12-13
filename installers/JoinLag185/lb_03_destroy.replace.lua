function ListView:destroy()
	if self._lazyConn then self._lazyConn:Disconnect(); self._lazyConn = nil end   -- [JoinLag185]
	self._want = nil
	for i = #self.entries, 1, -1 do
