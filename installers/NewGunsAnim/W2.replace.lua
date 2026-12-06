		if AmmoInClip == cfg.ClipSize or SpareAmmo <= 0 then return end
		Reloading = true
		if cfg.ServerAmmo then pcall(function() Receiver:FireServer("ReloadStart") end) end   -- [NewGunsAnim v1] le serveur compte les balles
		Extra.reloadAimAt, Extra.chamberAimAt = nil, nil
