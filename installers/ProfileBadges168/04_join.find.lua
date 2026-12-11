Players.PlayerAdded:Connect(function(p)
	task.delay(6, BADGE.publish, p)    -- après le chargement du VIP et des boosts