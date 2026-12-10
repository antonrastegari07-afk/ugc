		-- [ArmFix152] les armes animées (Barrett M82A1, Mk47 mutant, Honeybadger : attribut GunAnimSet /
		--   GunAnimOn) ont leurs épaules en Motor6D et leurs propres animations de tir 3e personne.
		--   L'ancienne animation « Recoil » du kit prenait les épaules à chaque tir → le bras gauche
		--   lâchait l'arme (chez toi en 3e personne ET chez les autres, car l'animation est répliquée).
		--   On ne la charge donc plus pour ces armes ; les anciennes armes ne changent pas.
		local animatedGun = tool:GetAttribute("GunAnimSet") ~= nil or tool:GetAttribute("GunAnimOn") == true
		if cfg.UseRecoilAnim and recoilAnim and MyHumanoid and not animatedGun then RecoilTrack = MyHumanoid:LoadAnimation(recoilAnim) end