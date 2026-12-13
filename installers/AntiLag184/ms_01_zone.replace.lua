	-- [AntiLag184] ⚡ avant : TOUTES les pièces de la zone étaient listées chaque seconde (sans limite).
	--   Maintenant : on regarde seulement la position de chaque joueur (≈ 15 calculs). Même zone, même résultat.
	local joueursDetectes = {}

	for _, joueur in ipairs(game.Players:GetPlayers()) do
		local ch = joueur.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hrp and hrp:IsA("BasePart") and estDansZone(hrp.Position) then
			joueursDetectes[joueur] = true

			-- Si le joueur vient d'entrer
			if not joueursActifs[joueur] then
				joueursActifs[joueur] = true
				missileEvent:FireClient(joueur, "EntrerZone", {
					zonePosition = zoneSpawn.Position,
					zoneSize = zoneSpawn.Size
				})
			end
		end
	end
