local function isArenaTool(t)
	return t:GetAttribute("ArenaWeapon") == true or t:GetAttribute("JackScythe") ~= nil
