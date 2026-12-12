	if lastBounce[uid] and os.clock() - lastBounce[uid] < (B.Cooldown or 3) * 0.85 - 0.1 then return false, "cooldown" end
	-- [Noel179] 🛡️ rebond en l'air : désactivé dans la config, ou déjà utilisé depuis le dernier contact avec le sol
	if not grounded(c) and (B.AirBounce == false or airUsed[uid]) then return false, "air_twice" end
