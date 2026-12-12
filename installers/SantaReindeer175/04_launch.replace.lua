	-- [SantaReindeer175] collecte du renne (pas comme les pages) : 2 bonds de joie sur place en se tournant vers Santa,
	--   cloche, puis bouffée de neige + grelots et il s'envole au galop dans le ciel avec une traînée d'étoiles
	rec.from = rec.cur or rec.base
	rec.data = data
	local santa = nearestSantaModel()
	local sr = santa and santa:FindFirstChild("HumanoidRootPart")
	local dir = sr and (sr.Position - rec.from.Position) * Vector3.new(1, 0, 1) or rec.from.LookVector * Vector3.new(1, 0, 1)
	if dir.Magnitude < 1 then dir = Vector3.new(0, 0, -1) end
	rec.dir = dir.Unit
	rec.prompt:Destroy()
	rec.hl.Enabled = true
	rec.hl.OutlineTransparency = 0
	rec.hl.FillTransparency = 0.72
	-- ✨ traînée d'étoiles dorées pendant le vol (allumée au décollage)
	rec.trail = new("ParticleEmitter", { Texture = FX.Tex("Star"), Rate = 45, LightEmission = 1, LightInfluence = 0,
		Lifetime = NumberRange.new(0.8, 1.3), Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(180, 180),
		Size = nseq({ 0, 0.5 }, { 1, 0 }), Color = seq(Color3.new(1, 1, 1), C_GOLD, C_RED), ZOffset = 0.5, Enabled = false }, rec.mid)
	pcall(function() rec.trail.Brightness = 3 end)
	FX.Sound("Bell", rec.mid, 0.6)
	FX.Sparkle(rec.mid.Position, 10, seq(Color3.new(1, 1, 1), C_GOLD), 4)
	table.insert(flying, rec)
	steppers.deer = deerStep
	ensureLoop()