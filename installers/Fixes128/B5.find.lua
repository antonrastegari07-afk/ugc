local function styleAmmo(hud)
	ammoHud = hud
	applying[hud] = true
	-- ⚠️ le cadre d'origine a le vieux style Roblox « RobloxRound » qui dessine SA PROPRE image (d'où
	--    les doubles bords et le texte barré) → style normal, on dessine nous-mêmes la pilule
	hud.Style = Enum.FrameStyle.Custom
	hud.BackgroundColor3 = Color3.fromRGB(18, 20, 26); hud.BackgroundTransparency = 0.2; hud.BorderSizePixel = 0
	applying[hud] = nil
	local corner = hud:FindFirstChildWhichIsA("UICorner") or Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0); corner.Parent = hud
	local function tidy(ch)
		if ch.Name == "PvPAmmoText" or ch.Name == "PvPAmmoBar" or ch.Name == "EmptyMagLabel" then return end
		if ch:IsA("UIStroke") then ch.Enabled = false
		elseif ch:IsA("UIPadding") then
			ch.PaddingTop, ch.PaddingBottom, ch.PaddingLeft, ch.PaddingRight = UDim.new(), UDim.new(), UDim.new(), UDim.new()
		elseif ch.Name == "ClipAmmo" and ch:IsA("TextLabel") then
			ch.TextTransparency = 1; ch.TextStrokeTransparency = 1
		elseif ch:IsA("GuiObject") then ch.Visible = false end
	end
	for _, ch in ipairs(hud:GetChildren()) do tidy(ch) end
	hud.ChildAdded:Connect(function(ch)
		tidy(ch)
		if ch.Name == "EmptyMagLabel" and ch:IsA("TextLabel") then
			ch.FontFace = FONT; ch.TextSize = 15
		end
	end)
	local empty = hud:FindFirstChild("EmptyMagLabel")
	if empty and empty:IsA("TextLabel") then empty.FontFace = FONT; empty.TextSize = 15 end

	local txt = hud:FindFirstChild("PvPAmmoText") or Instance.new("TextLabel")
	txt.Name = "PvPAmmoText"; txt.BackgroundTransparency = 1; txt.RichText = true
	txt.Size = UDim2.new(1, -8, 1, -7); txt.Position = UDim2.fromOffset(4, 0); txt.TextYAlignment = Enum.TextYAlignment.Center
	txt.FontFace = FONT; txt.TextScaled = false; txt.TextColor3 = Color3.new(1, 1, 1)
	txt.ZIndex = hud.ZIndex + 2; txt.Parent = hud
	local barBg = hud:FindFirstChild("PvPAmmoBar") or Instance.new("Frame")
	barBg.Name = "PvPAmmoBar"; barBg.BorderSizePixel = 0
	barBg.BackgroundColor3 = Color3.new(1, 1, 1); barBg.BackgroundTransparency = 0.82
	barBg.AnchorPoint = Vector2.new(0.5, 1); barBg.Position = UDim2.new(0.5, 0, 1, -3)
	barBg.Size = UDim2.new(1, -20, 0, 3); barBg.ZIndex = hud.ZIndex + 1; barBg.Parent = hud
	local fill = barBg:FindFirstChild("Fill") or Instance.new("Frame")
	fill.Name = "Fill"; fill.BorderSizePixel = 0; fill.BackgroundColor3 = Color3.fromRGB(255, 205, 70)
	fill.ZIndex = barBg.ZIndex + 1; fill.Parent = barBg
	for _, o in ipairs({ barBg, fill }) do
		local c = o:FindFirstChildWhichIsA("UICorner") or Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0); c.Parent = o
	end
	local clip = hud:FindFirstChild("ClipAmmo")
	local function refresh()
		local s = clip and clip.Text or ""
		local cur, max = s:match("(%d+)%s*/%s*(%d+)")
		cur, max = tonumber(cur), tonumber(max)
		local hh = math.max(10, hud.AbsoluteSize.Y)
		txt.TextSize = math.floor(hh * 0.6)
		if not cur then txt.Text = s return end
		local red = cur == 0
		txt.Text = string.format('<font color="%s">%d</font><font color="#B9BCC8" size="%d"> / %d</font>',
			red and "#FF4B4B" or "#FFFFFF", cur, math.max(8, math.floor(hh * 0.4)), max)
		local f = (max and max > 0) and math.clamp(cur / max, 0, 1) or 0
		fill.Size = UDim2.fromScale(f, 1)
		fill.BackgroundColor3 = red and Color3.fromRGB(255, 75, 75) or Color3.fromRGB(255, 205, 70)
	end
	if clip then clip:GetPropertyChangedSignal("Text"):Connect(refresh) end
	hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(refresh)
	local function again() if not applying[hud] then task.defer(placeAmmo) end end
	hud:GetPropertyChangedSignal("Position"):Connect(again)
	hud:GetPropertyChangedSignal("Size"):Connect(again)
	placeAmmo(); refresh()
end
