		local c = ctl()
		if not c then
			M.songCfg.placeholder = "Music player unavailable"
			M.song.paintBar()
			return
		end