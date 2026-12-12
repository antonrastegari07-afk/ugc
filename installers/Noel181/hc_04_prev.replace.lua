	local dir0 = bounceDir(hum)
	local prevLast = lastBounce   -- [N181] rendu si le rebond armé en l'air est annulé
	lastBounce = os.clock()
