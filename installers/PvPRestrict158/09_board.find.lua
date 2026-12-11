	elseif boardId == "exploit_infractions" then return { entries = readOrdered(EXPLOIT_RANK, n) or {} }
	end
	return { entries = {} }