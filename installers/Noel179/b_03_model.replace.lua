		-- [Noel179] 🔨 RewardModel = un objet de ReplicatedStorage montré en 3D (ex. le vrai marteau),
		--   utilisé tant que l'image (RewardImage) est vide dans C.Images
		local rimg = r.RewardImage
		if rimg == "" or (rimg and IMG[rimg] == "") then rimg = nil end
		if rimg then
			local i = f:FindFirstChild(r.RewardLabel or "ImageLabel")
			if i and i:IsA("ImageLabel") then
				i.Image = img(rimg)
				i.ScaleType = Enum.ScaleType.Fit
				local old = i:FindFirstChild("QS_RewardModel")
				if old then old:Destroy() end
			end
		elseif r.RewardModel then
			local i = f:FindFirstChild(r.RewardLabel or "ImageLabel")
			if i and i:IsA("ImageLabel") and not i:FindFirstChild("QS_RewardModel") then
				i.Image = ""
				local vp = Instance.new("ViewportFrame")
				vp.Name = "QS_RewardModel"
				vp.BackgroundTransparency = 1
				vp.AnchorPoint = Vector2.new(0.5, 0.5)
				vp.Position = UDim2.fromScale(0.5, 0.5)
				vp.Size = UDim2.fromScale(1.12, 1.12)
				vp.ZIndex = i.ZIndex + 1
				vp.Ambient = Color3.fromRGB(175, 165, 180)
				vp.LightColor = Color3.fromRGB(255, 244, 226)
				vp.LightDirection = Vector3.new(-0.6, -1, -0.5)
				local ar = Instance.new("UIAspectRatioConstraint")
				ar.AspectRatio = 1
				ar.Parent = vp
				vp.Parent = i
				task.spawn(function()
					local o = game:GetService("ReplicatedStorage")
					for part in tostring(r.RewardModel):gmatch("[^/]+") do o = o and o:WaitForChild(part, 30) end
					if not o or not vp.Parent then return end
					local m = o:Clone()
					local handle = m:FindFirstChild("Handle") or m:FindFirstChildWhichIsA("BasePart", true)
					if not handle then m:Destroy() return end
					for _, d in ipairs(m:GetDescendants()) do
						if d:IsA("LuaSourceContainer") then d:Destroy() elseif d:IsA("BasePart") then d.Anchored = true end
					end
					m.Parent = vp
					local cam = Instance.new("Camera")
					cam.FieldOfView = 20
					cam.Parent = vp
					vp.CurrentCamera = cam
					-- marteau en diagonale, la masse en haut à droite (repère du manche = GripC1 de l'outil)
					local c1 = m:GetAttribute("GripC1")
					local R0 = handle.CFrame.Rotation * (typeof(c1) == "CFrame" and c1.Rotation or CFrame.new())
					local a, d = R0.YVector, -R0.ZVector
					local p = a:Cross(d).Unit
					local ok, cf, size = pcall(function() return m:GetBoundingBox() end)
					local center = ok and cf.Position or handle.Position
					local rad = ok and size.Magnitude / 2 or 3
					local dist = rad / math.sin(math.rad(cam.FieldOfView / 2)) * 0.8
					cam.CFrame = CFrame.fromMatrix(center - d * dist, (a - p).Unit, (a + p).Unit)
				end)
			end
		end
