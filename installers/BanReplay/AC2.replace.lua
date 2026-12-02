	st.warnings = (ok and newCount) or ((st.warnings or 0) + 1)
	local count = st.warnings
	if _G.BanReplay then pcall(_G.BanReplay.OnWarning, player, count, nil, vType) end   -- 🎬 [BanReplay v1]
