		if armed and not onFloor(hum) then return end   -- [N181] armé en l'air : l'impact attend un VRAI sol (collidable)
		if armed and not reached then return end   -- [N182] posé AVANT l'impact de l'animation : on reste au sol jusqu'à l'impact
