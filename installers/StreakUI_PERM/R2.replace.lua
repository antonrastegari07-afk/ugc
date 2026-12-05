	-- [StreakUI v5] installeur unique : récompenses permanentes + mot PERMANENT + OK vert + jours dorés
	[35] = { type = "points", amount = 25000,                     image = "rbxassetid://97693677869695", label = "25,000 Points" },

	-- ♾️ [StreakUI v2] RÉCOMPENSES PERMANENTES : gardées TANT QUE LA STREAK TIENT.
	--    Streak perdue (et pas récupérée) → l'objet est retiré. Il revient en atteignant ce jour à nouveau.
	--    type = "perm" · kind = "gun"  → arme du 1v1 (comme les armes de streak 1 jour)
	--                    kind = "gear" → objet du sac (Slap Hand, coils), redonné à chaque réapparition
	--    toolName = nom EXACT du Tool dans ServerStorage
	-- [StreakUI v3] « (Permanent) » écrit en toutes lettres (comme « (1 day) »)
	[40]  = { type = "perm", kind = "gear", toolName = "Slap Hand",    image = "rbxassetid://120851567501837", label = "Slap Hand (Permanent)" },
	[50]  = { type = "perm", kind = "gun",  toolName = "ShotGun",      image = "rbxassetid://93286076885365",  label = "ShotGun (Permanent)" },
	[60]  = { type = "perm", kind = "gear", toolName = "SpeedCoil",    image = "rbxassetid://99170415",        label = "Speed Coil (Permanent)" },
	[75]  = { type = "perm", kind = "gun",  toolName = "AK47",         image = "rbxassetid://103303630616096", label = "AK47 (Permanent)" },
	[90]  = { type = "perm", kind = "gear", toolName = "Gravity Coil", image = "rbxassetid://16619617",        label = "Gravity Coil (Permanent)" },
	[100] = { type = "perm", kind = "gun",  toolName = "Minigun",      image = "rbxassetid://132199729083079", label = "Minigun (Permanent)" },
}
