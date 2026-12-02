	progressLoaded[userId]  = true
	CPFix.confirmed[userId] = true   -- 🛡️ [CPFix v1] rebirth = retour voulu au Checkpoint 1
	savedCheckpoint[userId] = nil
	requestCheckpointWrite(userId, FIRST_CP)
