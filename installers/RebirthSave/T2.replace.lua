	if not authTime then
		-- 🔄 [RebirthSave v1] rebirth déjà appliqué par le serveur juste avant → normal, rien à faire
		if player:GetAttribute("JustRebirthed") then return end
		-- Aucune autorisation : le remote a été appelé hors du parcours normal.
