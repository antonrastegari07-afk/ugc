						-- 🛡️ [PtsSafe v1] date mise à jour : une copie de secours plus ancienne ne peut plus annuler ce reset
						if type(old) == "table" then old.points = 0 ; old.lastSavedAt = os.time() end
