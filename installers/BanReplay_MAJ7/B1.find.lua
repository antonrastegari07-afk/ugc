		elseif S.tab == "live" then
			local live = S.data.live or {}
			if #live == 0 then note(body, 1, "Personne n'est enregistré sur ce serveur en ce moment.") end
			for i, r in ipairs(live) do
				row(body, i * 2, r.u, tostring(r.n), string.format("%s · depuis %d s · caméra %s", r.manual and "manuel" or "anti-cheat",
					r.secs or 0, r.cam and "✅" or "❌"), "💾 Sauver", C.GREEN_DARK, function()
					local res, err = call("save", r.u)
					toast(res and "💾 Replay sauvegardé" or ("⚠️ " .. tostring(err)), res ~= nil)
				end)
				row(body, i * 2 + 1, r.u, "⏹ Arrêter l'enregistrement de " .. tostring(r.n), "", "⏹ Stop", C.RED_DARK, function()
					call("stop", r.u) ; S.data = nil ; screen(false)
				end)
			end
		else
			note(body, 1, "Lance l'enregistrement d'un suspect (2 min glissantes, s'arrête seul après 10 min). "
				.. "Puis 💾 Sauver dans « En cours » quand tu as ta preuve.", C.TEXT_GREY)
			for i, p in ipairs(S.data.online or {}) do
				if p.u ~= player.UserId then
					row(body, 1 + i, p.u, tostring(p.d or p.n), "@" .. tostring(p.n), "🔴 Enregistrer", RED, function()
						local res, err = call("start", p.u)
						toast(res and ("🔴 Enregistrement de " .. tostring(p.n)) or ("⚠️ " .. tostring(err)), res ~= nil)
						S.data = nil ; S.tab = "live" ; screen(false)
					end)
				end
			end
		end
