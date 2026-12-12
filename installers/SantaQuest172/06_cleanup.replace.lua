	-- [SantaQuest172] on range les effets du module de CETTE chaîne (Santa ou Jack)
	local cineM = (s.profile.Chain == "Santa") and DV.santaCine or DV.cineMod
	if cineM and s.profile.Chain then pcall(cineM.Cleanup, s.inCine == true) end