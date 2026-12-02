	state = {time=now, busy=true}; invokeState[admin.UserId] = state
	local safe, result = pcall(function()
