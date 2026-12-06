		if AmmoInClip == cfg.ClipSize or SpareAmmo <= 0 then return end
		Reloading = true
		Extra.reloadAimAt, Extra.chamberAimAt = nil, nil
