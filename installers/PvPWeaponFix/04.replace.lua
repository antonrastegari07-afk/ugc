			tool:SetAttribute("ArenaWeapon", true)   -- arme du PvP (détruite à la sortie)
			pcall(function() tool.CanBeDropped = false end)   -- 🛡️ [PvPDupFix v1] impossible à lâcher / ramasser
