	-- [Fix190] on ne bloque que la MÊME notif répétée (joined, joined…) en moins de 2 s.
	--   joined → left → joined passe toujours, même très vite (avant : la 2e « joined » était bloquée).
	local alKey = tostring(player.UserId)
	local alDir = isJoined and "j" or "l"
	local alNow = os.clock()
	local alPrev = alLastNotif[alKey]
	if alPrev and alPrev.d == alDir and alNow - alPrev.t < 2 then return end
	alLastNotif[alKey] = { d = alDir, t = alNow }
