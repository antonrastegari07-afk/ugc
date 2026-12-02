	if not ok then return false, "save_failed" end
	if snapshot then data[uid] = { e = snapshot.e, cb = tonumber(snapshot.cb) or 0, h = snapshot.h } end -- [SubPopup v6]
