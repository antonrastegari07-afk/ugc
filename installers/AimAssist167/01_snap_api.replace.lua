	local Snap = {}
	-- [AimAssist167] DE LOIN seulement : le cercle « ça touche » ne dépasse plus la taille du perso à l'écran
	--   (avant : même cercle en pixels à 150 studs qu'à 10 → le perso minuscule était facile à toucher).
	--   Avec un MINIMUM (FarMinFrac × le cercle normal) : de très loin, il reste une petite aide.
	--   De près, le perso est plus grand que le cercle → rien ne change.
	function Snap.FarCapPx(depth)
		if not depth or depth <= 0.5 then return math.huge end
		local A = cfg.LiveFeel.Assist
		local pxPerStud = camera.ViewportSize.Y / (2 * math.tan(math.rad(camera.FieldOfView) / 2) * depth)
		local body = (IsMobile and (A.MobileBodyCap or 2.0) or (A.PCBodyCap or 1.3)) * 2.5 * pxPerStud
		return math.max(body, Snap.RadiusPx() * (A.FarMinFrac or 0.55))
	end
	-- [AimAssist167] 📱 suivi mobile : 1 de près → 0 de loin (avant : pleine force jusqu'à 600 studs)
	function Snap.TrackFall(dist)
		local A = cfg.LiveFeel.Assist
		local full, zero = A.TrackFullUntil or 80, A.TrackZeroAt or 400
		if not dist or dist <= full then return 1 end
		if dist >= zero then return 0 end
		return 1 - (dist - full) / (zero - full)
	end
