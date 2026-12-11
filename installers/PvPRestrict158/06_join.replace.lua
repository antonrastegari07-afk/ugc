	if targetJobId == JOB_ID then return end
	-- [PvPRestrict158] restreint du PvP → pas de téléport vers une arène (message + bouton remis)
	if _G.PvPRestrict and _G.PvPRestrict.Blocked(player) then
		joinFailedEvent:FireClient(player, "restricted")
		return
	end
