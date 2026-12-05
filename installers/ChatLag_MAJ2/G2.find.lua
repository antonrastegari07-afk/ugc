	local rebuildQueued = false
	local camConn
	local function hookCamera()
		if camConn then camConn:Disconnect() end
		local cam = workspace.CurrentCamera
		if not cam then return end
		camConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			if rebuildQueued then return end
			rebuildQueued = true
			task.delay(0.1, function()
				rebuildQueued = false
				if frame.Parent then build() end
			end)
		end)
	end
	hookCamera()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(hookCamera)
