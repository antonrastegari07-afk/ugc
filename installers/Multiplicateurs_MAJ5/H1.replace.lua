		local strip = Instance.new("Frame")
		strip.Name = "BoostBadges"
		strip.BackgroundTransparency = 1
		strip.Position = UDim2.new(0, ix, 0, y)
		strip.Size = UDim2.new(1, -ix - 8, 0, chipH)
		strip.ClipsDescendants = true
		strip.ZIndex = 13
		strip.Parent = hc
		local ll = Instance.new("UIListLayout")
		ll.FillDirection = Enum.FillDirection.Horizontal
		ll.SortOrder = Enum.SortOrder.LayoutOrder
		ll.Padding = UDim.new(0, 4)
		ll.Parent = strip
		-- 📐 [MultiReg v5] hauteur de la carte = badges + la ligne « points / Robux dépensés »
		--    (avant : la carte était remise à une hauteur fixe → points et bouton Robux coupés / cachés)
		local stripH = chipH
		local function fit()
			if not (hc.Parent and strip.Parent) then return end
			strip.Size = UDim2.new(1, -ix - 8, 0, stripH)
			local bottom = y + stripH + 8
			local foot = hc:FindFirstChild("AdminCurrencyFooter")
			if foot and foot:IsA("GuiObject") then
				foot.Position = UDim2.fromOffset(8, y + stripH + 6)
				bottom = y + stripH + 6 + foot.Size.Y.Offset + 6
			end
			hc.Size = UDim2.new(1, 0, 0, bottom)
		end
		hc.ChildAdded:Connect(function(c)
			if c.Name == "AdminCurrencyFooter" then task.defer(fit) end
		end)
		fit()
		-- plusieurs lignes si les badges ne tiennent pas (téléphone) : la carte grandit avec
		if pcall(function() ll.Wraps = true end) then
			strip.ClipsDescendants = false
			ll:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				stripH = math.max(chipH, math.ceil(ll.AbsoluteContentSize.Y))
				fit()
			end)
		end
