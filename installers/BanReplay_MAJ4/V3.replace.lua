		--  [BanReplay v4] ReplicatedStorage au lieu du PlayerGui : réplication garantie,
		--  jamais touché par le streaming. L'admin en fait une copie locale tout de suite.
		model.Parent = rigFolder
		task.delay(120, function() if model.Parent then model:Destroy() end end)
