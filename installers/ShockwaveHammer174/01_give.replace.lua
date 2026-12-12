local function giveTool(player, name)
	-- [ShockwaveHammer174] le marteau numéroté est donné par ShockwaveHammer_Server (numéro de série, doré, médaillon).
	--   Jamais le modèle de ChristmasEventTools (il sert seulement à dire « ce palier existe »).
	--   Donné en tâche à part : la réservation du numéro (DataStore) ne bloque pas l'achat ; un échec est réessayé à la réapparition.
	if name == "ShockwaveHammer" then
		local H = _G.ShockwaveHammer
		if not (H and type(H.Give) == "function") then
			warn("⚠️ [ChristmasEvent] ShockwaveHammer_Server pas encore prêt : marteau redonné à la prochaine apparition")
			return false
		end
		task.spawn(function()
			local ok, res = pcall(H.Give, player)
			if not ok then warn("⚠️ [ChristmasEvent] marteau : " .. tostring(res)) end
		end)
		return true
	end
	local tpl = toolTemplate(name)