local function teleportAfterReload(player, character, cf)
	local ac = _G.AntiFlyTP
	if type(ac) == "table" and type(ac.AddGrace) == "function" then
		pcall(ac.AddGrace, player, 8, "afk_reload")
	end
	safeTeleport(character, cf)
end