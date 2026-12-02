		-- 🛡️ [PtsSafe v1] copie de secours AVANT la sauvegarde de départ (quota MemoryStore séparé) :
		--    • s'il rejoint un autre serveur avant la fin de cette sauvegarde → il y retrouve ses points à jour
		--    • si la sauvegarde échoue → rien n'est perdu (récupéré au prochain chargement)
		local stashAt = os.time()
		local stashed = _G.PtsSafe and _G.PtsSafe.stash(userId, totalPoints, "leave")
		local saveOk = secureSave(userId, totalPoints)
		if not saveOk and stashed then
			_G.PtsSafe.repairLater(userId, totalPoints, stashAt)   -- réécrit dès que possible, sans écraser du plus récent
		end

		if saveOk then
