			-- [Fixes121] fenêtre ouverte (CursorFreeUI) : on ne re-locke PAS la souris
			if not IsMobile and not firstPerson and not workspace:GetAttribute("AnimEditorFreeze") and not WeaponSharedState.UICursorFree() then
