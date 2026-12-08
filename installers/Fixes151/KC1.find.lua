WC.OnKill = function(isMulti)
	if isMulti then hide(0.06) return end   -- DOUBLE KILL prend la place
	if K.OnlyInArena ~= false and player:GetAttribute("InArena") ~= true then return end
	show()
end