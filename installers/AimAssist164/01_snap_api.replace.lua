	local Snap = {}
	-- [AimAssist164] module d'aide façon Fortnite (chargé une seule fois ; absent = false → ancienne aide)
	function Snap.AAGet()
		if Snap.AA == nil then
			local m = script.Parent:FindFirstChild("AimAssistFN")
			local ok, mod = false, nil
			if m then ok, mod = pcall(require, m) end
			Snap.AA = (ok and type(mod) == "table") and mod or false
		end
		return Snap.AA or nil
	end
	-- [AimAssist164] ralentissement de la vue sur la cible (1 = vitesse normale)
	function Snap.AAFriction()
		local A = Snap.AAGet()
		if not A or not GetSetting("SettingAimAssist", true) then return 1 end
		return A.Friction()
	end
	-- [AimAssist164] zoom : 1 hors visée, plus grand dans une lunette → le cercle garde le même ANGLE
	--   (avant : même taille en pixels → dans la lunette il couvrait bien moins de terrain = aide plus faible)
	function Snap.Zoom()
		local base = math.rad((cfg.ADS and cfg.ADS.HipFOV) or 70) / 2
		local cur = math.rad(math.clamp(camera.FieldOfView, 1, 120)) / 2
		return math.max(1, math.tan(base) / math.tan(cur))
	end
	-- [AimAssist164] PC : plafond proportionnel à la taille du perso à l'écran (de loin, il rétrécit avec lui)
	function Snap.BodyCapPx(depth)
		if not depth or depth <= 0.5 then return math.huge end
		local pxPerStud = camera.ViewportSize.Y / (2 * math.tan(math.rad(camera.FieldOfView) / 2) * depth)
		return (cfg.LiveFeel.Assist.PCBodyCap or 1.2) * 2.5 * pxPerStud
	end
