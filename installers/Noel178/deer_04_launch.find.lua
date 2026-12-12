	rec.from = rec.model:GetPivot()
	rec.data = data
	local santa = nearestSantaModel()
	local sr = santa and santa:FindFirstChild("HumanoidRootPart")
	local dir = sr and (sr.Position - rec.from.Position) * Vector3.new(1, 0, 1) or rec.from.LookVector * Vector3.new(1, 0, 1)
	if dir.Magnitude < 1 then dir = Vector3.new(0, 0, -1) end
	rec.dir = dir.Unit
	rec.prompt:Destroy()
	rec.hl.Enabled = true
	rec.hl.OutlineTransparency = 0.2
	-- ✨ traînée d'étoiles dorées pendant le vol
	rec.trail = new("ParticleEmitter", { Texture = FX.Tex("Star"), Rate = 45, LightEmission = 1, LightInfluence = 0,
		Lifetime = NumberRange.new(0.8, 1.3), Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(180, 180),
		Size = nseq({ 0, 0.5 }, { 1, 0 }), Color = seq(Color3.new(1, 1, 1), C_GOLD, C_RED), ZOffset = 0.5 }, rec.mid)
	pcall(function() rec.trail.Brightness = 3 end)
	FX.Sound("Jingle", rec.mid, 0.6)
	FX.Sparkle(rec.mid.Position, 18, seq(Color3.new(1, 1, 1), C_GOLD), 6)
	table.insert(flying, rec)
	steppers.deer = deerStep
	ensureLoop()
	local char = player.Character
	if char then   -- ton perso s'illumine une seconde
		local h = new("Highlight", { Name = "DeerGlow", Adornee = char, FillColor = Color3.fromRGB(255, 226, 160), FillTransparency = 0.5,
			OutlineColor = Color3.new(1, 1, 1), OutlineTransparency = 0.1, DepthMode = Enum.HighlightDepthMode.Occluded }, char)
		tween(h, 0.9, { FillTransparency = 1, OutlineTransparency = 1 })
		task.delay(1, function() h:Destroy() end)
	end