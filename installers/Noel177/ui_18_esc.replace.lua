	if input.KeyCode == Enum.KeyCode.ButtonB or input.KeyCode == Enum.KeyCode.Escape then
		if hammerInfo.visible and hammerInfo.visible() then hammerInfo.close() else close() end   -- [Noel177]
