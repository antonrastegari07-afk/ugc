	if left > (rowH + 8) * 3 then return end
	self._pageAt188, self._canvasAt188 = built, canvas188   -- [Lag188]
	self._want = built + lazyPage(self)
	self:render(list)
end
