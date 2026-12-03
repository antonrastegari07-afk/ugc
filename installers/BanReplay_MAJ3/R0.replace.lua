		hz = CFG.HZ, why = r.why, camSeen = r.camSeen,
		-- [BanReplay v3] type de corps (R6 / R15) : le lecteur fabrique le même → ses animations jouent
		rig = (function()
			local h = pl and pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
			return h and h.RigType.Name or nil
		end)(),
