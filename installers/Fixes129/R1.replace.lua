	function SetReloadingTextVisible(v, dur, segs)
		-- [Fixes129] prévient le compteur de munitions mobile (3 points animés pendant le rechargement)
		pcall(function()
			local h = WeaponGui and WeaponGui:FindFirstChild("AmmoHud")
			if h then h:SetAttribute("PvPReloading", v and true or nil) end
		end)
