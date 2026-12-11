		-- [MapVoteFix165] le modèle est gardé AVANT son chargement (jusqu'à 5 s) mais t0 n'est posé qu'après :
		--   entre les deux, os.clock() - nil faisait une erreur à CHAQUE image (spam rouge + petit lag).
		if not win.model or not win.t0 then camAt(0) return end   -- en attente du modèle
		camAt(os.clock() - win.t0)