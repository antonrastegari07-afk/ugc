			local hipMult = GetHipSensMult()   -- 🆕 réglage "sensibilité arme en main"
			-- 🎯 [LockAim v1] PC en visée épaule : ta sensibilité de visée (comme en 1re personne)
			if Extra.lockAimOn and not IsMobile then hipMult = Extra.lockAimSens() end
