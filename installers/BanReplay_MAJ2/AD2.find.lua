		if S.tab == "saved" then
			local list = S.data.list or {}
			if #list == 0 then
				note(body, 1, "Aucun replay. Un replay est sauvegardé automatiquement quand l'anti-cheat bannit "
					.. "(ou prive d'UGC) un joueur qu'il enregistrait, ou avec 💾 dans « En cours ».")
			end
			for i = 1, math.min(#list, S.shown) do
				local e = list[i]
				row(body, i, e.u, string.format("%s  ·  il y a %s", tostring(e.d or e.n or e.u), ago(e.at)),
					string.format("%s · %s images", tostring(e.reason), tostring(e.frames)), "▶ Voir", RED,
					function() task.spawn(watch, e.k) end)
			end
			if #list > S.shown then
				row(body, 9999, 1, "…", (#list - S.shown) .. " de plus", "Voir plus", C.BG_LIGHT,
					function() S.shown += 25 ; screen(false) end)
			end
