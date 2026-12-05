if checkpointEvent then
	checkpointEvent.OnClientEvent:Connect(updateStage)
else
	warn("CheckpointUpdated event not found")
end
