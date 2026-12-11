		return scale * camera.ViewportSize.Y * cfg.LiveFeel.Assist.SnapRadius * Snap.Zoom()   -- [AimAssist164] × zoom
	end
	-- Rayon PLANCHER en pixels (aimbot minimal, proportionnel à l'écran)
	function Snap.MinRadiusPx()
		local SA = cfg.SnapAssist
		local scale = IsMobile and (SA.MinRadiusScaleMobile or 0) or (SA.MinRadiusScalePC or 0)
		return scale * camera.ViewportSize.Y * cfg.LiveFeel.Assist.SnapRadius * Snap.Zoom()   -- [AimAssist164] × zoom
	end