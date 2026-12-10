	function Snap.CursorPos()
		return CursorPosLocal()
	end
	-- [AimClose152] 📱 proximité 0..1 (MOBILE seulement) : 0 au-delà de CloseFar → de loin RIEN ne change.
	function Snap.Close(dist)
		local AC = cfg.LiveFeel.Assist
		if not IsMobile or not dist or (AC.CloseBoost or 0.25) <= 0 then return 0 end
		local far, near = AC.CloseFar or 25, AC.CloseNear or 8
		if far <= near then return 0 end
		return math.clamp((far - dist) / (far - near), 0, 1)
	end
	-- [AimClose152] demi-taille PRUDENTE d'une pièce à l'écran, en pixels (sa plus petite dimension)
	function Snap.HalfPx(part, depth)
		if not part or not depth or depth <= 0.5 then return 0 end
		local s = part.Size
		local pxPerStud = camera.ViewportSize.Y / (2 * math.tan(math.rad(camera.FieldOfView) / 2) * depth)
		return math.min(s.X, s.Y, s.Z) * 0.5 * pxPerStud
	end
