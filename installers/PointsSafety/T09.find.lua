			pcall(function()
				SESSION_LOCK_STORE:SetAsync("lock_" .. userId, {
					points = data.points,
