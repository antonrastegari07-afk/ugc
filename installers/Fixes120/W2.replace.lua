	tool.Destroying:Connect(function()
		HardResetVisualState()
		CleanupAllMobileUI()
		if WeaponGui then pcall(function() WeaponGui:Destroy() end); WeaponGui = nil end   -- [Fixes120] pas de panneau orphelin
	end)
