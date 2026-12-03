	if ok and type(data) == "table" and type(data.firstJoin) == "number" then
		local v = (os.time() - data.firstJoin) <= TOLERANCE
		_G.__tutoFJ[userId] = { at = os.clock(), v = v }
		return v
	end
	_G.__tutoFJ[userId] = { at = os.clock(), v = false }
	return false
