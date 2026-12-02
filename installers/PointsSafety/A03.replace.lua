			if _G.LossGuard and _G.LossGuard.setLastSaved then
				pcall(function() _G.LossGuard.setLastSaved(userId, 0) end)
			end
			if _G.PtsSafe and _G.PtsSafe.clear then task.spawn(_G.PtsSafe.clear, userId) end   -- 🛡️ [PtsSafe v1] copie de secours effacée
