			local allowed = allowedHorizontalSpeed(hum, tools, st.floorSpeed)
			if ham then allowed = math.max(allowed, ham.h) end   -- [Noel179] 🔨 élan d'un rebond (jusqu'à l'atterrissage)
