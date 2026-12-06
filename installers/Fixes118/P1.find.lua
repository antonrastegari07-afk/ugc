		local dir
		if flat.Magnitude > 4 then
			dir = flat.Unit                                  -- sens de la course
		else
			local lv = cam.CFrame.LookVector
			local fl = Vector3.new(lv.X, 0, lv.Z)
			dir = fl.Magnitude > 0.05 and fl.Unit or Vector3.new(0, 0, -1)   -- là où tu regardes
		end
		local lead = flat * CFG.LEAD
		if lead.Magnitude > CFG.LEAD_MAX then lead = lead.Unit * CFG.LEAD_MAX end
		local center = root.Position + dir * (CFG.AHEAD * S.scale) + lead
			+ Vector3.new(CFG.UPWIND, CFG.UP * S.scale, 0)
		S.part.CFrame = CFrame.lookAt(center, center + dir)
