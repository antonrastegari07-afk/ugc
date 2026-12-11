	if currentModel then
		-- [MapSwap164] l'ancienne map part par petits paquets (scripts arrêtés d'abord) ; module absent → comme avant
		local okStage, Stage = pcall(function() return require(script.Parent:FindFirstChild("MapStage164")) end)
		if okStage and type(Stage) == "table" and Stage.destroy then Stage.destroy(currentModel) else currentModel:Destroy() end
	end
