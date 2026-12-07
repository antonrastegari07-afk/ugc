	-- [Fixes121] fenêtre ouverte (CursorFreeUI) : on ne re-locke PAS la souris
	if not IS_TOUCH and mode == "lock" and not Shared.UICursorFree() then
