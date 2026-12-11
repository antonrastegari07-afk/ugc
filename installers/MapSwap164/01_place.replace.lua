	-- [MapSwap164] la géométrie arrive par petits paquets (≈ 0,4 s) au lieu d'un seul bloc de ~10 000
	--   objets en une image (le « lag toutes les 10-30 min » ressenti par tout le serveur). Module absent → comme avant.
	local okStage, Stage = pcall(function() return require(script.Parent:FindFirstChild("MapStage164")) end)
	if okStage and type(Stage) == "table" and Stage.place then Stage.place(newModel, liveFolder) else newModel.Parent = liveFolder end
	local newSpawns = collectSpawns(info, newModel)