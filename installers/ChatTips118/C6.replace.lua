	while not otherMsg do task.wait(5) end   -- [ChatTips118] personne n'a écrit depuis le dernier tip : on attend
	while LP:GetAttribute("InArena") == true do task.wait(5) end
	local t = nextTip()
	otherMsg = false
