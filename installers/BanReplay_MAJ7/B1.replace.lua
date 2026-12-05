		elseif S.tab == "live" then
			local live = S.data.live or {}
			if #live == 0 then note(body, 1, "Personne n'est enregistré sur CE serveur en ce moment.") end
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
			-- 🌍 [BanReplay v7] enregistrements en cours sur les AUTRES serveurs
			local function xRefresh()
				if S.xLoading then return end
				S.xLoading = true
				task.spawn(function()
					local res, err = call("xlive")
					S.xLoading = false
					if res then S.xlive, S.xliveAt, S.xErr = res.list or {}, os.time(), nil else S.xErr = err end
					if currentScreen == "replays" and window.Visible and S.tab == "live" then screen(false) end
				end)
			end
			if S.xlive == nil and not S.xErr then xRefresh() end
			local x = S.xlive or {}
			row(body, 500, player.UserId, "🌍 Autres serveurs",
				S.xLoading and "Recherche en cours (3 s)…"
					or (S.xErr and ("⚠️ " .. tostring(S.xErr)))
					or string.format("%d enregistrement(s) · mis à jour il y a %d s", #x, os.time() - (S.xliveAt or os.time())),
				"🔄 Actualiser", C.BG_LIGHT, function() S.xErr = nil ; xRefresh() ; screen(false) end)
			for i, r in ipairs(x) do
				local left = tonumber(r.l)
				row(body, 500 + i * 2, r.u, "🌍 " .. tostring(r.n),
					string.format("autre serveur · %s · depuis %d s%s · caméra %s",
						r.x and "lancé à distance" or (r.m and "manuel" or "anti-cheat"), tonumber(r.s) or 0,
						left and string.format(" · sauvegarde auto dans %d min", math.ceil(left / 60)) or "",
						r.c and "✅" or "❌"),
					"💾 Sauver", C.GREEN_DARK, function()
						toast("💾 Envoi à son serveur…", true)
						task.spawn(function()
							local res, err = call("xsave", { r.u, r.job })
							toast(res and "💾 Replay sauvegardé (visible dans 📼 Sauvegardés d'ici quelques secondes)"
								or ("⚠️ " .. tostring(err)), res ~= nil)
						end)
					end)
				row(body, 500 + i * 2 + 1, r.u, "⏹ Arrêter " .. tostring(r.n) .. " (sans sauver)", "", "⏹ Stop", C.RED_DARK, function()
					task.spawn(function()
						local res, err = call("xstop", { r.u, r.job })
						toast(res and "⏹ Arrêté" or ("⚠️ " .. tostring(err)), res ~= nil)
						S.xlive = nil ; S.xErr = nil
						if currentScreen == "replays" and window.Visible and S.tab == "live" then screen(false) end
					end)
				end)
			end
		else
			-- 🔎 [BanReplay v7] recherche : joueur de ce serveur OU d'un autre serveur
			local bh = IS_MOBILE and 30 or 36
			local bw = IS_MOBILE and 100 or 140
			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(1, 0, 0, bh)
			bar.BackgroundTransparency = 1
			bar.LayoutOrder = 1
			bar.ZIndex = 11
			bar.Parent = body
			local tb = Instance.new("TextBox")
			tb.Size = UDim2.new(1, -(bw + 6), 1, 0)
			tb.BackgroundColor3 = C.BG_DARK
			tb.BorderSizePixel = 0
			tb.Font = FONT
			tb.PlaceholderText = "🔎 Pseudo exact ou ID (même sur un autre serveur)"
			tb.PlaceholderColor3 = C.TEXT_DIM
			tb.Text = S.xq or ""
			tb.TextColor3 = C.TEXT_WHITE
			tb.TextSize = IS_MOBILE and 12 or 15
			tb.TextXAlignment = Enum.TextXAlignment.Left
			tb.ClearTextOnFocus = false
			tb.ZIndex = 12
			tb.Parent = bar
			corner(tb, 9) ; stroke(tb, C.BORDER_SUBTLE, 1)
			local tp = Instance.new("UIPadding") ; tp.PaddingLeft = UDim.new(0, 10) ; tp.Parent = tb
			local holder = Instance.new("Frame")
			holder.Size = UDim2.new(0, bw, 1, 0)
			holder.Position = UDim2.new(1, -bw, 0, 0)
			holder.BackgroundTransparency = 1
			holder.ZIndex = 12
			holder.Parent = bar
			local go = actionButton(holder, { color = RED, strokeColor = C.BORDER_BRIGHT, text = "🔴 Enregistrer",
				textSize = IS_MOBILE and 11 or 13, radius = 8, zIndex = 13 })
			local busy = false
			local function xstart()
				if busy then return end
				local q = string.gsub(string.gsub(tb.Text or "", "^%s+", ""), "%s+$", "")
				if q == "" then toast("Tape le pseudo ou l'ID du joueur", false) return end
				busy, S.xq = true, q
				toast("🔎 Recherche de " .. q .. " sur tous les serveurs…", true)
				task.spawn(function()
					local res, err = call("xstart", tonumber(q) or q)
					busy = false
					if res then
						toast(res.remote and ("🔴 " .. tostring(res.n) .. " est enregistré sur son serveur (sauvegarde auto à la fin)")
							or ("🔴 Enregistrement de " .. tostring(res.n)), true)
						S.data, S.xlive, S.xErr, S.tab = nil, nil, nil, "live"
					else
						toast("⚠️ " .. tostring(err), false)
					end
					if currentScreen == "replays" and window.Visible then screen(false) end
				end)
			end
			go.MouseButton1Click:Connect(xstart)
			tb.FocusLost:Connect(function(enter) if enter then xstart() end end)
			note(body, 2, "Lance l'enregistrement d'un suspect (2 min glissantes, s'arrête seul après 10 min). "
				.. "Puis 💾 Sauver dans « En cours » quand tu as ta preuve. Sur un autre serveur, la sauvegarde "
				.. "se fait aussi toute seule à la fin des 10 min ou s'il quitte.", C.TEXT_GREY)
			for i, p in ipairs(S.data.online or {}) do
				if p.u ~= player.UserId then
					row(body, 10 + i, p.u, tostring(p.d or p.n), "@" .. tostring(p.n), "🔴 Enregistrer", RED, function()
						local res, err = call("start", p.u)
						toast(res and ("🔴 Enregistrement de " .. tostring(p.n)) or ("⚠️ " .. tostring(err)), res ~= nil)
						S.data = nil ; S.tab = "live" ; screen(false)
					end)
				end
			end
		end
