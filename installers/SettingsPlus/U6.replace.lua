local frames = 0
-- ⚡ AUTO PERFORMANCE dans LES DEUX SENS (0 = High · 1 = Medium · 2 = Low · 3 = Custom)
--    [SettingsPlus v1] réécrit : rapide, sans faux positifs, presque gratuit
--    • Ne juge QUE les secondes « normales » : une seconde avec un pic réseau (ping qui
--      grimpe d'un coup, gros téléchargement comme au chargement du jeu) est IGNORÉE.
--    • Attend que le jeu soit chargé (+8 s), puis 5 s après chaque respawn ou changement.
--    • Moyenne glissante (~3 s) : baisse en ~5 s si ça rame vraiment, remonte après 20 s fluides.
--    • 1 petit calcul par seconde, rien d'autre.
local AP = { ema = nil, peak = 0, bad = 0, good = 0, quietUntil = 0, raisedAt = -1e9, cap = 0,
	ping = nil, recv = nil, was = false, readyAt = nil }
RunService.RenderStepped:Connect(function() frames += 1 end)
player.CharacterAdded:Connect(function() AP.quietUntil = math.max(AP.quietUntil, os.clock() + 5) end)
task.spawn(function()
	while true do
		task.wait(1)
		local fps = frames
		frames = 0
		local now = os.clock()
		local on = loaded and get("SettingAutoPerf") == true
		local ping = (hud.Enabled or on) and readPing() or 0
		if hud.Enabled then
			hudLbl.Text = string.format("FPS %d", fps)
			hudPing.Text = string.format("PING %d ms", ping)
		end
		if on and not AP.was then   -- vient d'être activé : petite attente, mesures à zéro
			AP.quietUntil = math.max(AP.quietUntil, now + 3)
			AP.ema, AP.bad, AP.good = nil, 0, 0
		end
		AP.was = on
		if on then
			if not AP.readyAt and game:IsLoaded() then AP.readyAt = now + 8 end
			local okR, recv = pcall(function() return StatsService.DataReceiveKbps end)
			recv = (okR and type(recv) == "number") and recv or 0
			-- pic réseau = nettement au-dessus de la moyenne lente du joueur
			local spike = AP.ping ~= nil and ((ping > AP.ping * 1.8 and ping > AP.ping + 80)
				or (recv > 60 and recv > AP.recv * 2.5))
			local w = spike and 0.02 or 0.1
			AP.ping = AP.ping and (AP.ping + (ping - AP.ping) * w) or ping
			AP.recv = AP.recv and (AP.recv + (recv - AP.recv) * w) or recv
			if AP.readyAt and now >= AP.readyAt and now >= AP.quietUntil and not spike and fps > 0 then
				AP.ema = AP.ema and (AP.ema + (fps - AP.ema) * 0.35) or fps
				AP.peak = math.max(AP.peak * 0.998, fps)
				local low = math.min(24, AP.peak * 0.7)                    -- écran bloqué à 30 FPS → seuil adapté
				local good = math.max(28, math.min(50, AP.peak * 0.85))
				AP.bad = (fps < low + 2) and (AP.bad + 1) or 0
				AP.good = (AP.ema >= good) and (AP.good + 1) or 0
				local cur = tonumber(get("SettingPerfPreset")) or 0
				local target
				if AP.ema < low and AP.bad >= 4 and cur ~= 2 then
					target = (cur == 0) and 1 or 2           -- High → Medium → Low (Custom → Low)
					if now - AP.raisedAt < 90 then AP.cap = math.max(AP.cap, target) end
				elseif AP.good >= 20 and (cur == 1 or cur == 2) and cur - 1 >= AP.cap then
					target = cur - 1                         -- Low → Medium → High
					AP.raisedAt = now
				end
				if target then
					AP.ema, AP.bad, AP.good = nil, 0, 0
					AP.quietUntil = now + 5
					applyPreset(target)
					local name = (C.PerfPresets[target] and C.PerfPresets[target].name) or "?"
					if target > cur or cur == 3 then
						toast("PERFORMANCE: " .. string.upper(name), "Low FPS detected. Change it in Settings > Performance.")
					else
						toast("PERFORMANCE: " .. string.upper(name), "Your FPS are better: graphics turned back up.")
					end
				end
			end
		end
		if panelOpen and currentSub == "stats" then refreshStats() end
		if panelOpen and currentSub == "feedback" then fbRefresh() end
	end
end)
