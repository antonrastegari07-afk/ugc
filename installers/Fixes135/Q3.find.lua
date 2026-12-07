local function fit()
	local cam = workspace.CurrentCamera
	local vp = (cam and cam.ViewportSize.Y > 1) and cam.ViewportSize or Vector2.new(1280, 720)
	scale.Scale = math.min(1, (vp.X - 24) / PW, (vp.Y - 24) / PH)
end