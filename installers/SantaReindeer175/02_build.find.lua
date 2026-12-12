local onPrompt  -- fwd
local function buildDeer(i, cf)
	local tpl = ASSETS and ASSETS:FindFirstChild("Reindeer")
	local m = anchorAll(tpl and tpl:Clone() or fallbackDeer())
	m.Name = "Reindeer" .. i
	if UI.DeerScale ~= 1 then pcall(function() m:ScaleTo(m:GetScale() * UI.DeerScale) end) end
	-- le bas du modèle sur la cachette (le pivot d'un modèle à toi peut être au centre)
	local okB, bcf, bsz = pcall(function() return m:GetBoundingBox() end)
	local lift = 0
	if okB then lift = m:GetPivot().Position.Y - (bcf.Position.Y - bsz.Y / 2) end
	local base = cf * CFrame.new(0, lift, 0)
	m:PivotTo(base)
	m.Parent = world()
	local size = okB and bsz or Vector3.new(2, 5, 3)
	local rec = { i = i, model = m, base = base, state = "idle", t = math.random() * 10, outline = 0, size = size }
	local mid = new("Part", { Name = "DeerFx", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1,
		Size = Vector3.new(size.X, size.Y * 0.8, size.Z), CFrame = base * CFrame.new(0, size.Y / 2 - lift, 0), CastShadow = false }, m)
	rec.mid = mid
	rec.light = new("PointLight", { Color = Color3.fromRGB(255, 226, 170), Range = UI.LightRange, Brightness = UI.LightBrightness,
		Shadows = false }, mid)
	rec.stars = new("ParticleEmitter", { Texture = FX.Tex("Star"), Rate = UI.Stars, LightEmission = 1, LightInfluence = 0,
		Lifetime = NumberRange.new(0.8, 1.4), Speed = NumberRange.new(0.1, 0.4), SpreadAngle = Vector2.new(180, 180),
		Size = nseq({ 0, 0 }, { 0.4, 0.2 }, { 1, 0 }), Color = seq(Color3.new(1, 1, 1), C_GOLD), ZOffset = 0.4 }, mid)
	pcall(function() rec.stars.Brightness = 2.5 end)
	pcall(function() rec.stars.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume end)
	rec.hl = new("Highlight", { Name = "DeerOutline", Adornee = m, FillColor = Color3.new(1, 1, 1), FillTransparency = 1,
		OutlineColor = UI.OutlineColor, OutlineTransparency = 1, DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false }, m)
	rec.prompt = new("ProximityPrompt", { Name = "BringHome", ActionText = UI.PromptAction, ObjectText = UI.PromptObject,
		HoldDuration = UI.PromptHold, MaxActivationDistance = UI.PromptDistance, RequiresLineOfSight = false,
		KeyboardKeyCode = Enum.KeyCode.E, Style = Enum.ProximityPromptStyle.Default, Enabled = true }, mid)
	rec.prompt.Triggered:Connect(function() onPrompt(rec) end)
	rec.parts = {}
	for _, d in ipairs(m:GetDescendants()) do if d:IsA("BasePart") then rec.parts[d] = d.Transparency end end
	return rec
end