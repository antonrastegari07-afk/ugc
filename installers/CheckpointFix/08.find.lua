	progressLoaded[userId]  = true
	savedCheckpoint[userId] = nil
	requestCheckpointWrite(userId, FIRST_CP)
