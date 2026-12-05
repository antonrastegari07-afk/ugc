	-- [StreakUI v7] une erreur ici laissait « loading… » pour toujours → la streak est envoyée quand même
	local okLogin, errLogin = pcall(flameProcessLogin, player)  -- met à jour streak + save + attribs
	if not okLogin then
		warn("[Streak] login : " .. tostring(errLogin))
		pcall(flamePushAttribs, player, rec)
	end
