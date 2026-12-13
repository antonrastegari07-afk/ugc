	-- [JoinLag185] 🕒 l'heure est prise AVANT de chercher le nom : quand le joueur est déjà parti,
	--   la recherche du nom peut prendre quelques secondes et le redeem était classé trop tard.
	local redeemT = DateTime.now().UnixTimestampMillis
	local item = {
		id = entry.id or HttpService:GenerateGUID(false),
		u  = uid,
		n  = resolveName(uid, entry),
		a  = aid,
		an = entry.an or ("UGC " .. aid),
		t  = redeemT,   -- [Fixes120] heure du redeem
	}
