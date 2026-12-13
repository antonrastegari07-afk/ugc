	if left > (rowH + 8) * 3 then return end
	self._want = built + lazyPage(self)
	self:render(list)
end
