		model.Name = "ReplayRig_" .. rigCount[player.UserId]
		--  [BanReplay v3] un avatar non-Archivable ne se copie pas (:Clone() = nil côté admin)
		model.Archivable = true
		for _, d in ipairs(model:GetDescendants()) do pcall(function() d.Archivable = true end) end
