	local item = {
		id = entry.id or HttpService:GenerateGUID(false),
		u  = uid,
		n  = resolveName(uid, entry),
		a  = aid,
		an = entry.an or ("UGC " .. aid),
		t  = DateTime.now().UnixTimestampMillis,   -- [Fixes120] heure du redeem
	}
