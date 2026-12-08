		-- [Fixes147] la balle part au CENTRE DE L'ÉCRAN ENTIER (mesuré sur 2 captures : l'impact y est pile).
		--   Le repère « zone sûre » de la v146 décalait encore la croix de quelques pixels vers le bas.
		local cx = math.floor(vx / 2)
		local cy = math.floor(vy / 2)
