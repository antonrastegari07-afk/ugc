	if CONFIG.responsive then
		local rebuildQueued = false
		local function onViewport()
			if rebuildQueued then return end
			rebuildQueued = true
			task.delay(0.1, function()
				rebuildQueued = false
				if imageLabel.Parent then buildGlow() end
			end)
		end
		local camConn
		local function hookCamera()
			if camConn then camConn:Disconnect() end
			local cam = workspace.CurrentCamera
			if cam then camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(onViewport) end
		end
		hookCamera()
		workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hookCamera)
	end
