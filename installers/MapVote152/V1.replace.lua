local menuScale = Instance.new("UIScale", panel)

-- [MapVote152] 🚪 bouton EXIT ARENA collé à DROITE du panneau de vote (même look que le vrai bouton Exit).
--   Pourquoi un bouton à part ? Le vrai (ExitArenaGui) est placé par d'autres scripts (bouton enter 1v1,
--   MobilePvPButtons, ArenaHUD, CombatHUD) : le déplacer ici les ferait se battre. Celui-ci vit DANS le
--   panneau : il suit sa taille et sa place sur tous les écrans, et envoie le même ExitArena au serveur.
local VoteExit = { W = 150, H = 70, GAP = 16, DEPTH = 5, last = 0 }
do
	local EX_HI, EX_LO = Color3.fromRGB(255, 108, 100), Color3.fromRGB(212, 36, 44)
	local EX_EDGE, EX_OUT = Color3.fromRGB(128, 16, 26), Color3.fromRGB(58, 8, 14)
	local holder = Instance.new("Frame")
	holder.Name = "VoteExit"; holder.BackgroundTransparency = 1; holder.AnchorPoint = Vector2.new(0, 0.5)
	holder.Position = UDim2.new(1, VoteExit.GAP, 0.5, 0); holder.Size = UDim2.fromOffset(VoteExit.W, VoteExit.H)
	holder.ZIndex = 5; holder.Parent = panel
	local edge = Instance.new("Frame")
	edge.Name = "Edge"; edge.Size = UDim2.new(1, 0, 1, -VoteExit.DEPTH); edge.Position = UDim2.fromOffset(0, VoteExit.DEPTH)
	edge.BackgroundColor3 = EX_EDGE; edge.BorderSizePixel = 0; edge.ZIndex = 5; edge.Parent = holder
	Instance.new("UICorner", edge).CornerRadius = UDim.new(0, 12)
	local es = Instance.new("UIStroke", edge); es.Color = EX_OUT; es.Thickness = 2; es.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local btn = Instance.new("TextButton")
	btn.Name = "ExitButton"; btn.Text = ""; btn.AutoButtonColor = false; btn.BackgroundColor3 = WHITE
	btn.BorderSizePixel = 0; btn.Size = UDim2.new(1, 0, 1, -VoteExit.DEPTH); btn.ZIndex = 6; btn.Parent = holder
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
	local bs = Instance.new("UIStroke", btn); bs.Color = EX_OUT; bs.Thickness = 2; bs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	local gr = Instance.new("UIGradient", btn); gr.Color = ColorSequence.new(EX_HI, EX_LO); gr.Rotation = 90
	local function txt(t, y, size)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1; l.Text = t; l.FontFace = FREDOKA; l.TextColor3 = WHITE; l.TextSize = size
		l.Size = UDim2.new(1, -40, 0.5, 0); l.Position = UDim2.new(0, 36, y, 0); l.ZIndex = 7
		l.TextYAlignment = y == 0 and Enum.TextYAlignment.Bottom or Enum.TextYAlignment.Top
		local st = Instance.new("UIStroke", l); st.Color = EX_OUT; st.Thickness = 2.2
		st.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual; st.LineJoinMode = Enum.LineJoinMode.Round
		l.Parent = btn
		return l
	end
	txt("Exit", 0, 24); txt("Arena", 0.5, 20)
	local icon = txt("✖", 0, 20)
	icon.Size = UDim2.fromOffset(24, 24); icon.AnchorPoint = Vector2.new(0, 0.5); icon.Position = UDim2.new(0, 10, 0.5, 0)
	icon.TextYAlignment = Enum.TextYAlignment.Center
	-- il s'ENFONCE quand on appuie, comme le vrai
	local function press(down) btn.Position = down and UDim2.fromOffset(0, VoteExit.DEPTH) or UDim2.new() end
	btn.MouseButton1Down:Connect(function() press(true) end)
	btn.MouseButton1Up:Connect(function() press(false) end)
	btn.MouseLeave:Connect(function() press(false) end)
	btn.Activated:Connect(function()
		task.delay(0.08, press, false)
		if not inArena or os.clock() - VoteExit.last < 1 then return end   -- même anti double-clic (1 s)
		VoteExit.last = os.clock()
		local ev = ReplicatedStorage:FindFirstChild("ExitArena")
		if ev and ev:IsA("RemoteEvent") then ev:FireServer() end
	end)
	VoteExit.holder = holder
end
