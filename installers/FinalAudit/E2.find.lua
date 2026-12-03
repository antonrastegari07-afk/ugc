	if ok and type(data) == "table" and type(data.firstJoin) == "number" then
		return (os.time() - data.firstJoin) <= TOLERANCE
	end

	return false
