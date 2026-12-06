	local isExplosive = listHas(CombatSettings.HitValidation and CombatSettings.HitValidation.ExplosiveWeapons, tool.Name)
		or cfg.Explosive == true   -- [NewGunsAnim v2] lance-roquette des nouvelles armes (comme le RPG)
