				-- 🛡️ [PtsSafe v1] copie de secours plus RÉCENTE que ce lock ? (départ dont la sauvegarde a échoué)
				if _G.PtsSafe then
					local alt = _G.PtsSafe.newerThan(userId, lockData.timestamp, lockData.points)
					if alt then return validatePoints(alt) end
				end
				return validatePoints(lockData.points)
