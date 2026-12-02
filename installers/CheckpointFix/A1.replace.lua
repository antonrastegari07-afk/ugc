				if hrp then hrp.CFrame = checkpoint.CFrame * CFrame.new(0, 3, 0) end
				-- 🛡️ [CPFix v1] TP fait par un admin = position voulue → le checkpoint touché compte
				if hrp and _G.CheckpointPositionConfirmed then _G.CheckpointPositionConfirmed[target.UserId] = true end
