	local function full()
		M.note.Visible = get("SettingMusicEnabled") == false
		local c = ctl()
		if not c then return end
		playL.Text = c.paused() and "▶" or "II"
		M.song.paintBar()
		if M.song.open then M.song.build() end
		paint()
	end