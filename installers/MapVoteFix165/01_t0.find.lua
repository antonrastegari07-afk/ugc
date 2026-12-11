		if not win.model then camAt(0) return end   -- en attente du modèle
		camAt(os.clock() - win.t0)