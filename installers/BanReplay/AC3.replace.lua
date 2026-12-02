	local userId = player.UserId
	-- 🎬 [BanReplay v1] le ban est décidé : on fige les dernières secondes comme preuve
	if _G.BanReplay then
		pcall(_G.BanReplay.SaveForBan, player,
			string.format("BAN anti-cheat · %s · %s · %d warnings", tostring(vType), tostring(details or ""), count))
	end

	--════════════════════════════════════════════════════════════════
	-- ⚙️ FICHE DU MODE BAN (panel → ⚙️ Modes → 🔨 Ban)
