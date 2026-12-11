	-- [SettingsPerf167] « Simple Textures » : seulement pour les pièces / SurfaceAppearance (avant : 1 tâche par objet
	--   chargé, même les welds, sons, attachments… → des milliers de tâches à chaque recharge de zone)
	if P.lowTex and (d:IsA("BasePart") or d:IsA("SurfaceAppearance")) then task.defer(flatten, d) end
end)