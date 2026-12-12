			reached = true   -- [N182] impact de l'animation atteint
			if (jumped or armed) and not onFloor(hum) then   -- [N181] armé en l'air : l'animation attend l'atterrissage
