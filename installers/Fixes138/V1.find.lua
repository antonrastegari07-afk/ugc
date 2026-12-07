	local charHiddenLocal = false
	SetWholeCharacterHidden = function(hidden)
		if charHiddenLocal == hidden and hidden then return end
		charHiddenLocal = hidden
		if not MyCharacter then return end
		local t = hidden and 1 or 0
