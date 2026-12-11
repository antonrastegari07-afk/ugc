		for key, pb in pairs(lbParked) do   -- [LBStream167] rangé depuis 10 min sans revenir → libéré
			if os.clock() - (pb.parkedAt or 0) > 600 or not pb.surfaceGui.Parent then
				lbParked[key] = nil
				pb.view:destroy(); pb.surfaceGui:Destroy(); pb.billboard:Destroy()
			end
		end
		if #boards > 0 and os.clock() - lastSync >= CFG.resyncDelay then