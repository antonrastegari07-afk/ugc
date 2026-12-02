			old.tx[pid] = now
			old.cb = (tonumber(old.cb) or 0) + math.floor(mult * days * DAY * CONFIG.CAP_MARGIN)
