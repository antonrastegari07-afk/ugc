	if lastBounce[uid] and os.clock() - lastBounce[uid] < (B.Cooldown or 3) * 0.85 - 0.1 then return false, "cooldown" end
