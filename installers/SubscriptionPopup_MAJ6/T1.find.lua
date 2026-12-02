			data[uid] = type(d) == "table" and { e = d.e, cb = tonumber(d.cb) or 0 } or { e = {}, cb = 0 }
