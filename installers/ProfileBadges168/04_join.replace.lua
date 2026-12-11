Players.PlayerAdded:Connect(function(p)
	task.delay(90, function() if p.Parent then saveBoost(p) end end)   -- [ProfileBadges168] 1re mémoire (boost + Roblox Plus) sans attendre 10 min
	task.delay(6, BADGE.publish, p)    -- après le chargement du VIP et des boosts