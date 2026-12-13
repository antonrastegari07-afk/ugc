	-- Obtenir les parties dans la région (plus efficace)
	local partsInRegion = workspace:FindPartsInRegion3(region, nil, math.huge)

	-- Créer un set des joueurs détectés dans la zone
	local joueursDetectes = {}

	for _, part in pairs(partsInRegion) do
		if part.Name == "HumanoidRootPart" and part.Parent then
			local joueur = game.Players:GetPlayerFromCharacter(part.Parent)
			if joueur then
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
	end
