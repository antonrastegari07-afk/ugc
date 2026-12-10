	{ Id = "Settings", ScreenGui = "SettingsUI", Trigger = "Enabled", KeepWholeGui = true },
	-- [MapVote152] 🗳️ VOTE DE MAP : pendant le vote, TOUTES les autres interfaces sont cachées (HUD, boutons,
	--   offres…), puis remises exactement comme avant. Le bouton Exit Arena est DANS le panneau de vote
	--   (à sa droite), donc on n'a pas besoin de garder le vrai. Pas de flou ni de zoom (le vote a son fond noir).
	--   Priorité 90 : une fenêtre ouverte pendant le vote ne passe pas devant (sauf le Rookie Guide).
	{ Id = "MapVote", ScreenGui = "MapVoteGui", Trigger = "Enabled", KeepWholeGui = true, Priority = 90,
		CameraEffects = false, ReplaceKeepScreenGuis = true, KeepScreenGuis = {} },
