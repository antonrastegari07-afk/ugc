	stageMax[userId] = nil
	CPFix.confirmed[userId] = nil    -- 🛡️ [CPFix v1]
	CPFix.refusedLog[userId] = nil
	CPFix.rescueAt[userId] = nil
	_G.PlayersInArena[userId] = nil
end)
