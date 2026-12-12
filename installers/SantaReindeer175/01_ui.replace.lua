	DeerScale = 1,                       -- taille du renne (× ton modèle Assets ▸ Reindeer, ou le renne dessiné)
	-- [SantaReindeer175] ton vrai renne (Import 3D) : mis à la bonne taille, pattes au sol, anim de repos
	DeerHeight = 7,                      -- hauteur du renne, bois compris (studs) ; 0 = garder la taille du modèle
	DeerYaw = 0,                         -- degrés en plus si ton renne ne regarde pas du bon côté
	SnapToGround = true,                 -- pose les pattes sur le sol sous la cachette (la Part peut être un peu enfoncée)
	AnimRadius = 140,                    -- l'anim de repos ne tourne qu'à moins de … studs (perf)
	SwaySpeed = 0.45, SwayAngle = 0,     -- [SantaReindeer175] 0 : le vrai renne bouge déjà avec son anim
	LightRange = 9, LightBrightness = 0.8,
	Stars = 3,
	OutlineDistance = 22,                -- effets d'approche à moins de … studs
	OutlineColor = Color3.fromRGB(0, 0, 0),          -- [SantaReindeer175] contour NOIR, toujours visible
	NearGlow = Color3.fromRGB(255, 236, 170),        -- [SantaReindeer175] lueur chaude quand tu t'approches