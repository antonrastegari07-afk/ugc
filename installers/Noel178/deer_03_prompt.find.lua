	FX.Sound("Bell", rec.mid, 0.5)
	tween(rec.light, 0.5, { Brightness = 1.6, Range = UI.LightRange + 3 })
	tween(rec.hl, 0.3, { OutlineTransparency = 0, FillTransparency = 0.8 })