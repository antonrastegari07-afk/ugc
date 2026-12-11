-- [PvPRestrict158] 💬 Fenêtre affichée quand un joueur restreint essaie d'entrer en PvP.
--   Le texte vient du serveur (toujours la même phrase + temps restant). Rien d'autre ici :
--   aucune décision n'est prise par le client. Le nom contient « Notification » → UIFocus
--   la laisse visible AU-DESSUS des fenêtres ouvertes.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer

local event = ReplicatedStorage:WaitForChild("PvPRestrictNotice")
local gui, closeToken = nil, 0

local function build()
	gui = Instance.new("ScreenGui")
	gui.Name = "PvPRestrictNotification"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 60
	gui.Enabled = false

	local frame = Instance.new("Frame")
	frame.Name = "Panel"
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(460, 320)   -- [PvPRestrict158] plus haute : le texte d'appel (DM + preuves) y tient
	frame.BackgroundColor3 = Color3.fromRGB(30, 34, 48)
	frame.Parent = gui
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
	local stroke = Instance.new("UIStroke", frame)
	stroke.Color = Color3.fromRGB(220, 60, 60)
	stroke.Thickness = 3
	local cons = Instance.new("UISizeConstraint", frame)
	cons.MaxSize = Vector2.new(460, 320)
	local scale = Instance.new("UIScale", frame)
	local function fit()
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
		scale.Scale = math.clamp(math.min(vp.X / 500, vp.Y / 370), 0.55, 1)
	end
	fit()
	if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.BackgroundTransparency = 1
	title.Position = UDim2.fromOffset(16, 12)
	title.Size = UDim2.new(1, -32, 0, 34)
	title.Font = Enum.Font.FredokaOne
	title.TextScaled = true
	title.TextColor3 = Color3.fromRGB(255, 90, 90)
	title.Text = "⛔ PvP RESTRICTED"
	title.Parent = frame

	local body = Instance.new("TextLabel")
	body.Name = "Body"
	body.BackgroundTransparency = 1
	body.Position = UDim2.fromOffset(20, 52)
	body.Size = UDim2.new(1, -40, 1, -116)
	body.Font = Enum.Font.GothamMedium
	body.TextSize = 16
	body.TextScaled = true   -- [PvPRestrict158] le texte s'adapte à la place (16 max, 9 min)
	local tsc = Instance.new("UITextSizeConstraint", body)
	tsc.MaxTextSize = 16
	tsc.MinTextSize = 9
	body.TextWrapped = true
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.TextColor3 = Color3.fromRGB(235, 235, 245)
	body.Text = ""
	body.Parent = frame

	local ok = Instance.new("TextButton")
	ok.Name = "OkButton"
	ok.AnchorPoint = Vector2.new(0.5, 1)
	ok.Position = UDim2.new(0.5, 0, 1, -14)
	ok.Size = UDim2.fromOffset(140, 42)
	ok.BackgroundColor3 = Color3.fromRGB(70, 170, 90)
	ok.Font = Enum.Font.FredokaOne
	ok.TextScaled = true
	ok.TextColor3 = Color3.new(1, 1, 1)
	ok.Text = "OK"
	ok.AutoButtonColor = true
	ok.Parent = frame
	Instance.new("UICorner", ok).CornerRadius = UDim.new(0, 10)
	local pad = Instance.new("UIPadding", ok)
	pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 6), UDim.new(0, 6)
	ok.Activated:Connect(function()
		closeToken += 1
		gui.Enabled = false
	end)
	gui.Parent = player:WaitForChild("PlayerGui")
end

event.OnClientEvent:Connect(function(kind, text)
	if typeof(text) ~= "string" then return end
	if not gui or not gui.Parent then build() end
	gui.Panel.Title.Text = (kind == "ban") and "⛔ PvP BANNED" or "⛔ PvP RESTRICTED"
	gui.Panel.Body.Text = text
	gui.Enabled = true
	closeToken += 1
	local my = closeToken
	task.delay(12, function()
		if my == closeToken and gui then gui.Enabled = false end
	end)
	-- le bouton PvP avait prévu l'entrée (zone sans shift-lock) : on annule cette prédiction
	pcall(function()
		local WSS = require(ReplicatedStorage:WaitForChild("WeaponSystem"):WaitForChild("WeaponSharedState"))
		if not player:GetAttribute("InArena") then WSS.SetNoShiftLockZone(false) end
	end)
end)
