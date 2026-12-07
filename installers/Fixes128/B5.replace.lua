-- [Fixes128] 🔢 compteur de munitions : cadre peu arrondi, pas de barre, chiffres qui DÉFILENT
--   (comme un indicateur de munitions : en tirant le chiffre descend, en rechargeant il monte)
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local ROLL = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local AMMO_WHITE, AMMO_RED, AMMO_GREY = Color3.new(1, 1, 1), Color3.fromRGB(255, 75, 75), Color3.fromRGB(185, 188, 200)
local function styleAmmo(hud)
	ammoHud = hud
	applying[hud] = true
	-- ⚠️ le cadre d'origine a le vieux style Roblox « RobloxRound » qui dessine SA PROPRE image (d'où
	--    les doubles bords et le texte barré) → style normal, on dessine nous-mêmes le cadre
	hud.Style = Enum.FrameStyle.Custom
	hud.BackgroundColor3 = Color3.fromRGB(18, 20, 26); hud.BackgroundTransparency = 0.2; hud.BorderSizePixel = 0
	hud.ClipsDescendants = false
	applying[hud] = nil
	local corner = hud:FindFirstChildWhichIsA("UICorner") or Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.18, 0); corner.Parent = hud
	local function tidy(ch)
		if ch.Name == "PvPAmmoCount" or ch.Name == "EmptyMagLabel" then return end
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

	-- compteur : [chiffres qui défilent] + « / 30 » plus petit
	local box = hud:FindFirstChild("PvPAmmoCount") or Instance.new("Frame")
	box.Name = "PvPAmmoCount"; box.BackgroundTransparency = 1; box.Size = UDim2.fromScale(1, 1)
	box.ZIndex = hud.ZIndex + 1; box.Parent = hud
	for _, c in ipairs(box:GetChildren()) do c:Destroy() end
	local list = Instance.new("UIListLayout")
	list.FillDirection = Enum.FillDirection.Horizontal; list.SortOrder = Enum.SortOrder.LayoutOrder
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center; list.VerticalAlignment = Enum.VerticalAlignment.Center
	list.Parent = box
	local slots = {}          -- un cadre « fenêtre » par chiffre (de gauche à droite)
	local maxLbl = Instance.new("TextLabel")
	maxLbl.Name = "Max"; maxLbl.BackgroundTransparency = 1; maxLbl.FontFace = FONT; maxLbl.TextColor3 = AMMO_GREY
	maxLbl.LayoutOrder = 100; maxLbl.ZIndex = box.ZIndex; maxLbl.TextXAlignment = Enum.TextXAlignment.Left
	maxLbl.Parent = box
	local big, small, digitW = 14, 10, 9
	local function digitLabel(slot, ch, yScale)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1; l.FontFace = FONT; l.TextSize = big; l.Text = ch
		l.TextColor3 = slot.color; l.Size = UDim2.fromScale(1, 1); l.Position = UDim2.fromScale(0, yScale)
		l.ZIndex = box.ZIndex + 1; l.Parent = slot.frame
		return l
	end
	local function newSlot(i)
		local f = Instance.new("Frame")
		f.Name = "D" .. i; f.BackgroundTransparency = 1; f.ClipsDescendants = true; f.LayoutOrder = i
		f.Size = UDim2.fromOffset(digitW, big + 4); f.ZIndex = box.ZIndex; f.Parent = box
		local s = { frame = f, ch = "", color = AMMO_WHITE }
		s.label = digitLabel(s, "", 0)
		return s
	end
	-- dir : 1 = le nombre BAISSE (le nouveau chiffre arrive par le haut), -1 = il MONTE, 0 = sans animation
	local function setDigit(s, ch, dir, color)
		if s.color ~= color then
			s.color = color
			for _, l in ipairs(s.frame:GetChildren()) do if l:IsA("TextLabel") then l.TextColor3 = color end end
		end
		if s.ch == ch then return end
		s.ch = ch
		if dir == 0 then s.label.Text = ch return end
		local old = s.label
		local nw = digitLabel(s, ch, -dir)
		s.label = nw
		TweenService:Create(nw, ROLL, { Position = UDim2.fromScale(0, 0) }):Play()
		local t = TweenService:Create(old, ROLL, { Position = UDim2.fromScale(0, dir) })
		t.Completed:Once(function() old:Destroy() end)
		t:Play()
	end
	local function sizes()
		local hh = math.max(10, hud.AbsoluteSize.Y)
		big = math.floor(hh * 0.62); small = math.max(8, math.floor(hh * 0.4))
		digitW = math.ceil(TextService:GetTextSize("0", big, Enum.Font.FredokaOne, Vector2.new(999, 999)).X)
		for _, s in ipairs(slots) do
			s.frame.Size = UDim2.fromOffset(digitW, big + 4)
			for _, l in ipairs(s.frame:GetChildren()) do if l:IsA("TextLabel") then l.TextSize = big end end
		end
		maxLbl.TextSize = small
	end
	local clip = hud:FindFirstChild("ClipAmmo")
	local last
	local function refresh(animate)
		local s = clip and clip.Text or ""
		local cur, max = s:match("(%d+)%s*/%s*(%d+)")
		cur, max = tonumber(cur), tonumber(max)
		if not cur then return end
		local str = tostring(cur)
		local dir = 0
		if animate and last and cur ~= last then dir = (cur < last) and 1 or -1 end
		if #slots ~= #str then   -- nombre de chiffres différent : on refait les fenêtres (sans animation)
			for _, sl in ipairs(slots) do sl.frame:Destroy() end
			table.clear(slots)
			for i = 1, #str do slots[i] = newSlot(i) end
			sizes(); dir = 0
		end
		local color = (cur == 0) and AMMO_RED or AMMO_WHITE
		for i = 1, #str do setDigit(slots[i], str:sub(i, i), dir, color) end
		maxLbl.Text = " / " .. tostring(max)
		local w = TextService:GetTextSize(maxLbl.Text, small, Enum.Font.FredokaOne, Vector2.new(999, 999))
		maxLbl.Size = UDim2.fromOffset(math.ceil(w.X) + 2, big + 4)
		last = cur
	end
	if clip then clip:GetPropertyChangedSignal("Text"):Connect(function() refresh(true) end) end
	hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() sizes(); refresh(false) end)
	local function again() if not applying[hud] then task.defer(placeAmmo) end end
	hud:GetPropertyChangedSignal("Position"):Connect(again)
	hud:GetPropertyChangedSignal("Size"):Connect(again)
	placeAmmo(); sizes(); refresh(false)
end
