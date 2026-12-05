			if res.perm then   -- [StreakUI v2] récompense permanente (tant que la streak tient)
				showClaimNotification("PERMANENT Reward!",   -- [StreakUI v3] le mot, pas le signe
					(res.label or "Reward") .. " — yours as long as your streak lasts!",
					Color3.fromRGB(255, 215, 70))
			elseif res.temp then
				showClaimNotification("Weapon Unlocked!",
