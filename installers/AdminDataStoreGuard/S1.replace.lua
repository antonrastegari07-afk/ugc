	state = {time=now, busy=true}; invokeState[admin.UserId] = state
	-- 🛡️ [DSGuard v1] l'admin panel ne doit JAMAIS vider le budget DataStore du serveur :
	--    les sauvegardes des points des joueurs utilisent le même budget. Budget bas → « occupé »,
	--    le panel redemande tout seul un peu plus tard (aucune lecture faite).
	do
		local okB, bud = pcall(function() return DataStoreService:GetRequestBudgetForRequestType(Enum.DataStoreRequestType.GetAsync) end)
		if okB and bud < 40 then state.busy = false ; return { throttled = true } end
	end
	local safe, result = pcall(function()
