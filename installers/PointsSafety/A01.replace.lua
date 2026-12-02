		print(string.format("[ADMIN] %s a reset les points de %d", adminPlayer.Name, userId))
		if _G.PtsSafe then _G.PtsSafe.log(userId, "admin_reset", adminPlayer.Name) end   -- 🛡️ [PtsSafe v1] trace durable
