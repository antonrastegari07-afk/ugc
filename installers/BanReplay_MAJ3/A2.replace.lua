		--  [BanReplay v3] en attendant (ou si l'avatar ne vient jamais) : un perso
		--  BLOCKY R6 classique qui imite le joueur (position + animations), au lieu
		--  de la silhouette rouge.
		local rigGen = 0
		local function makeBox()
			local m = Instance.new("Model")
			m.Name = "ReplayBlocky"
			local function part(name, size, color, transp)
				local p = Instance.new("Part")
				p.Name = name ; p.Size = size ; p.Color = color ; p.Transparency = transp or 0
				p.CanCollide = false ; p.CanQuery = false ; p.CanTouch = false ; p.Anchored = false
				p.TopSurface = Enum.SurfaceType.Smooth ; p.BottomSurface = Enum.SurfaceType.Smooth
				p.Parent = m
				return p
			end
			local skin, shirt, pants = Color3.fromRGB(245, 205, 48), Color3.fromRGB(13, 105, 172), Color3.fromRGB(39, 70, 45)
			local root = part("HumanoidRootPart", Vector3.new(2, 2, 1), skin, 1)
			root.Anchored = true
			local torso = part("Torso", Vector3.new(2, 2, 1), shirt)
			local head = part("Head", Vector3.new(2, 1, 1), skin)
			local hm = Instance.new("SpecialMesh")
			hm.MeshType = Enum.MeshType.Head ; hm.Scale = Vector3.new(1.25, 1.25, 1.25) ; hm.Parent = head
			local face = Instance.new("Decal")
			face.Name = "face" ; face.Texture = "rbxasset://textures/face.png" ; face.Parent = head
			local la = part("Left Arm", Vector3.new(1, 2, 1), skin)
			local ra = part("Right Arm", Vector3.new(1, 2, 1), skin)
			local ll = part("Left Leg", Vector3.new(1, 2, 1), pants)
			local rleg = part("Right Leg", Vector3.new(1, 2, 1), pants)
			local function motor(name, p0, p1, c0, c1)
				local j = Instance.new("Motor6D")
				j.Name = name ; j.Part0 = p0 ; j.Part1 = p1 ; j.C0 = c0 ; j.C1 = c1 ; j.Parent = p0
			end
			local RJ = CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0)
			local RS = CFrame.new(0, 0, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0)
			local LS = CFrame.new(0, 0, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0)
			motor("RootJoint", root, torso, RJ, RJ)
			motor("Neck", torso, head, CFrame.new(0, 1, 0) * RJ, CFrame.new(0, -0.5, 0) * RJ)
			motor("Right Shoulder", torso, ra, CFrame.new(1, 0.5, 0) * RS, CFrame.new(-0.5, 0.5, 0) * RS)
			motor("Left Shoulder", torso, la, CFrame.new(-1, 0.5, 0) * LS, CFrame.new(0.5, 0.5, 0) * LS)
			motor("Right Hip", torso, rleg, CFrame.new(1, -1, 0) * RS, CFrame.new(0.5, 1, 0) * RS)
			motor("Left Hip", torso, ll, CFrame.new(-1, -1, 0) * LS, CFrame.new(-0.5, 1, 0) * LS)
			local hum = Instance.new("Humanoid")
			hum.RigType = Enum.HumanoidRigType.R6
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			pcall(function() hum.EvaluateStateMachine = false end)
			hum.Parent = m
			animator = Instance.new("Animator")
			animator.Parent = hum
			m.PrimaryPart = root
			m.Parent = folder
			return m, root
		end
		rig, hrp = makeBox()
		task.spawn(function()
			--  [BanReplay v3] 2 essais ; le serveur fabrique le corps du MÊME type (R6/R15)
			--  que dans le replay pour que les animations du joueur jouent dessus.
			local src, blocky
			for attempt = 1, 2 do
				if not watching then return end
				if attempt == 2 then task.wait(3.2) end
				local r = call("rig", { D.uid, D.rig })
				if r and r.name then
					src = playerGui:WaitForChild(r.name, 15)
					blocky = r.blocky
				end
				if src then break end
			end
			if not watching then return end
			if not src then toast("⚠️ Avatar indisponible : perso blocky à la place", false) return end
			if blocky then toast("⚠️ Avatar du joueur indisponible : perso blocky à la place", false) end
			--  un avatar non-Archivable ne se copie pas (:Clone() = nil) → on force
			pcall(function()
				src.Archivable = true
				for _, d in ipairs(src:GetDescendants()) do d.Archivable = true end
			end)
			local ok, clone = pcall(function() return src:Clone() end)
			if not ok or not clone then ok, clone = true, src end   -- dernier recours : l'original
			for _, d in ipairs(clone:GetDescendants()) do
				if d:IsA("BasePart") then d.CanCollide = false ; d.CanQuery = false ; d.CanTouch = false ; d.Anchored = false end
			end
			local nh = clone:FindFirstChild("HumanoidRootPart")
			local hum = clone:FindFirstChildOfClass("Humanoid")
			if not nh or not hum then clone:Destroy() return end
			nh.Anchored = true
			hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			pcall(function() hum.EvaluateStateMachine = false end)
			if not clone.PrimaryPart then clone.PrimaryPart = nh end
			if hrp and hrp.Parent then clone:PivotTo(hrp.CFrame) end
			clone.Parent = folder
			for _, tr in pairs(tracks) do pcall(function() tr:Stop(0) end) end
			animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
			rigGen += 1   -- les animations seront rechargées sur le nouveau corps
			rig:Destroy()
			rig, hrp = clone, nh
		end)
