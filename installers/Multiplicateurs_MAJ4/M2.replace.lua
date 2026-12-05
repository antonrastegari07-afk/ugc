	-- ⚡ [MultiReg v4] Multiplicateur écrit juste après le nom, même look que le billboard des points
	--    (FredokaOne, « x%.2f », vert si > 1 sinon gris, contour noir, penché de -15°).
	--    Joueur sur ce serveur → sa vraie valeur (attribut PointsMultiplier, en direct, = au-dessus de sa tête).
	--    Sinon → le total calculé (pass + abonnements), affiché dès qu'il est connu.
	economy.MR_nameMult = function(hc, profile, total)
		if typeof(hc) ~= "Instance" or not hc.Parent then return end
		local want = profile.displayName or profile.name
		local nameL
		for _, c in ipairs(hc:GetChildren()) do
			if c:IsA("TextLabel") and c.Text == want then nameL = c break end
		end
		if not nameL then return end
		local m = hc:FindFirstChild("NameMult")
		if not m then
			m = Instance.new("TextLabel")
			m.Name = "NameMult"
			m.BackgroundTransparency = 1
			m.Font = Enum.Font.FredokaOne
			m.TextStrokeTransparency = 0.3
			m.TextXAlignment = Enum.TextXAlignment.Left
			m.TextSize = math.floor(nameL.TextSize * 0.85 + 0.5)
			m.Rotation = -15
			m.AutomaticSize = Enum.AutomaticSize.X
			m.Size = UDim2.new(0, 0, 0, nameL.Size.Y.Offset)
			m.ZIndex = nameL.ZIndex + 1
			m.Text = ""
			m.Parent = hc
			local baseW = nameL.Size.X.Offset
			local function place()
				if not (nameL.Parent and m.Parent) then return end
				-- le nom laisse la place au multiplicateur (il est coupé « … » s'il est très long)
				nameL.Size = UDim2.new(nameL.Size.X.Scale, baseW - m.AbsoluteSize.X - 10, nameL.Size.Y.Scale, nameL.Size.Y.Offset)
				local w = math.min(nameL.TextBounds.X, nameL.AbsoluteSize.X)
				m.Position = UDim2.new(nameL.Position.X.Scale, nameL.Position.X.Offset + w + 8,
					nameL.Position.Y.Scale, nameL.Position.Y.Offset)
			end
			m:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
			nameL:GetPropertyChangedSignal("TextBounds"):Connect(place)
			local plr = game:GetService("Players"):GetPlayerByUserId(tonumber(profile.userId) or 0)
			if plr then
				local conn = plr:GetAttributeChangedSignal("PointsMultiplier"):Connect(function()
					if m.Parent then economy.MR_nameMult(hc, profile, m:GetAttribute("Total")) end
				end)
				m.Destroying:Connect(function() conn:Disconnect() end)
			end
			task.defer(place)
		end
		if total ~= nil then m:SetAttribute("Total", total) end
		local plr = game:GetService("Players"):GetPlayerByUserId(tonumber(profile.userId) or 0)
		local b = plr and plr:GetAttribute("PointsMultiplier")
		if type(b) ~= "number" then
			local t = m:GetAttribute("Total")
			b = (type(t) == "number") and math.max(1, t) or nil
		end
		m.Text = b and string.format("x%.2f", b) or ""
		m.TextColor3 = (b and b > 1) and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(150, 150, 150)
	end
	economy.ProfileExtras = function(body, profile, hc)
		local uid = tonumber(profile and profile.userId)
		if not uid or not body or not body.Parent then return end
		pcall(economy.MR_nameMult, hc, profile, nil)   -- [MultiReg v4] valeur en direct tout de suite (joueur en ligne)
		local strip = headerStrip(hc)
