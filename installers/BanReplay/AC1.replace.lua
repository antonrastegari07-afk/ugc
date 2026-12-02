	TestLog.recordDetection(player, vType, details, conf, factors, counted)

	-- 🎬 [BanReplay v1] proche du seuil de sanction (seuil - 2 warnings) → la preuve vidéo s'enregistre
	if _G.BanReplay and not shadow then
		pcall(function()
			local thr = (acMode() == "ugc") and acWarningsToPunish()
				or (tonumber(acModeCfg("ban").warningsToPunish) or CONFIG.Punishment.BanAtWarning)
			_G.BanReplay.OnDetection(player, st.warnings or 0, thr, counted and "detection" or "signal",
				string.format("%s · %d%% · %s", tostring(vType), conf, tostring(details or "")))
		end)
	end
