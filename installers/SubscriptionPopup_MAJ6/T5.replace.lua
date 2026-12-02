			old.tx[pid] = now
			old.h = type(old.h) == "table" and old.h or {}   -- 🧾 [SubPopup v6] cadeau dans l'historique (0 Robux payés par le receveur)
			table.insert(old.h, { t = now, m = mult, r = 0, d = days, g = string.sub(tostring(fromName or "a friend"), 1, 24) })
			while #old.h > 15 do table.remove(old.h, 1) end
			old.cb = (tonumber(old.cb) or 0) + math.floor(mult * days * DAY * CONFIG.CAP_MARGIN)
