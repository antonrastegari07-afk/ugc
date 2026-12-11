	local Snap = {}
	-- [AimAssist165] module d'aide façon Fortnite (chargé une seule fois ; absent = false → ancienne aide)
	function Snap.AAGet()
		if Snap.AA == nil then
			local m = script.Parent:FindFirstChild("AimAssistFN")
			local ok, mod = false, nil
			if m then ok, mod = pcall(require, m) end
			Snap.AA = (ok and type(mod) == "table") and mod or false
		end
		return Snap.AA or nil
	end
	-- [AimAssist165] ralentissement de la vue sur la cible (1 = vitesse normale)
	function Snap.AAFriction()
		local A = Snap.AAGet()
		if not A or not GetSetting("SettingAimAssist", true) then return 1 end
		return A.Friction()
	end
	-- [AimAssist165] plafond proportionnel à la taille du perso à l'écran (PC ET mobile) : de loin et dans
	--   une visée, le cercle ne dépasse plus le corps. Le cercle garde sa taille en PIXELS (pas de × zoom :
	--   en v164 il grossissait en visée et dans la lunette → hitbox trop grosses).
	function Snap.BodyCapPx(depth)
		if not depth or depth <= 0.5 then return math.huge end
		local A = cfg.LiveFeel.Assist
		local pxPerStud = camera.ViewportSize.Y / (2 * math.tan(math.rad(camera.FieldOfView) / 2) * depth)
		return (IsMobile and (A.MobileBodyCap or 1.3) or (A.PCBodyCap or 1.0)) * 2.5 * pxPerStud
	end
