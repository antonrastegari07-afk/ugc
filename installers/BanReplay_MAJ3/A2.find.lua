		local function makeBox()
			local m = Instance.new("Model")
			local p = Instance.new("Part")
			p.Name = "HumanoidRootPart" ; p.Size = Vector3.new(2, 5, 1) ; p.Anchored = true ; p.CanCollide = false
			p.CanQuery = false ; p.CanTouch = false ; p.Color = RED ; p.Material = Enum.Material.Neon ; p.Transparency = 0.3
			p.Parent = m
			m.PrimaryPart = p
			m.Parent = folder
			return m, p
		end
		rig, hrp = makeBox()
		task.spawn(function()
			local r = call("rig", D.uid)
			local src = r and r.name and playerGui:WaitForChild(r.name, 10)
			if not src or not watching then return end
			local ok, clone = pcall(function() return src:Clone() end)
			if not ok or not clone then return end
			for _, d in ipairs(clone:GetDescendants()) do
				if d:IsA("BasePart") then d.CanCollide = false ; d.CanQuery = false ; d.CanTouch = false ; d.Anchored = false end
			end
			local nh = clone:FindFirstChild("HumanoidRootPart")
			local hum = clone:FindFirstChildOfClass("Humanoid")
			if not nh or not hum then clone:Destroy() return end
			nh.Anchored = true
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			clone.Parent = folder
			animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
			rig:Destroy()
			rig, hrp = clone, nh
		end)
