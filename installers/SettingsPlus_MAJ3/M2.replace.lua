	local function full()
		M.note.Visible = get("SettingMusicEnabled") == false
		local c = ctl()
		if not c then return end
		playL.Text = c.paused() and "▶" or "II"
		local nm = c.name()
		M.name.Text = (nm ~= "" and nm) or "..."   -- [SettingsPlus v3] titre en texte, centré
		paint()
	end
