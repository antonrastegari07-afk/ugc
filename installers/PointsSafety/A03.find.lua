			if _G.LossGuard and _G.LossGuard.setLastSaved then
				pcall(function() _G.LossGuard.setLastSaved(userId, 0) end)
			end
