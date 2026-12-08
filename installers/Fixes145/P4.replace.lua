	local scopeEls, scopeKey, scopeMaskKey = nil, nil, nil
	-- [Fixes145] 🧹 PENDANT LA LUNETTE : on ne garde que les BOUTONS de contrôle (+ les retours de tir).
	--   Tout le reste (shop, quêtes, compteurs, notifs, barre d'inventaire, liste des joueurs…) est caché
	--   le temps de viser, puis remis EXACTEMENT comme avant. Un menu que le jeu ferme / ouvre pendant
	--   la visée est respecté au retour. Rien n'est détruit.
	SCOPE.Keep = {
		ScopeGui = true, TouchGui = true,                                     -- lunette, joystick / saut Roblox
		MobileFireGui = true, MobileAimGui = true, MobileReloadGui = true,    -- tir, visée, recharge
		MobileViewGui = true, MobileInspectGui = true, MechanicsGui = true,   -- vue, inspection, sprint / glissade
		PvPJumpGui = true, PvPViewGui = true, ShiftLockButton = true,         -- saut PvP, vue PvP, shift-lock
		DamagePopupContainer = true, HitDirectionGui = true, HeadshotFXGui = true,   -- retours de tir
		KillFXGui = true, ShieldHitIconGui = true,
		ChargeBarGui = true, SnapRadiusGui = true,   -- gérés à chaque image par l'arme (sous la lunette)
	}
	SCOPE.HideCore = { "Backpack", "PlayerList", "EmotesMenu" }   -- barre d'inventaire, liste des joueurs, emotes
	SCOPE.hideUI = function(on)
		local H = SCOPE.hidden
		local SG = game:GetService("StarterGui")
		if not on then
			if not H then return end
			SCOPE.hidden = nil
			for _, c in ipairs(H.conns) do c:Disconnect() end
			for g, want in pairs(H.want) do
				if want and g.Parent and not g.Enabled then g.Enabled = true end
			end
			for _, t in ipairs(H.core) do
				pcall(function() if not SG:GetCoreGuiEnabled(t) then SG:SetCoreGuiEnabled(t, true) end end)
			end
			return
		end
		if H or not MyPlayer then return end
		local pg = MyPlayer:FindFirstChild("PlayerGui"); if not pg then return end
		H = { want = setmetatable({}, { __mode = "k" }), mine = setmetatable({}, { __mode = "k" }), conns = {}, core = {} }
		SCOPE.hidden = H
		local function take(g)
			if not g:IsA("ScreenGui") or SCOPE.Keep[g.Name] or H.want[g] ~= nil then return end
			H.want[g] = g.Enabled
			if g.Enabled then H.mine[g] = true; g.Enabled = false end
			table.insert(H.conns, g:GetPropertyChangedSignal("Enabled"):Connect(function()
				if SCOPE.hidden ~= H then return end
				if g.Enabled then                       -- le jeu le rallume : on s'en souvient, il reste caché
					H.want[g] = true; H.mine[g] = true; g.Enabled = false
				elseif H.mine[g] then H.mine[g] = nil   -- c'est notre propre écriture
				else H.want[g] = false end              -- le jeu l'a fermé lui-même : il restera fermé
			end))
		end
		for _, g in ipairs(pg:GetChildren()) do take(g) end
		table.insert(H.conns, pg.ChildAdded:Connect(function(g) if SCOPE.hidden == H then take(g) end end))
		for _, n in ipairs(SCOPE.HideCore) do
			local t = Enum.CoreGuiType[n]
			pcall(function() if SG:GetCoreGuiEnabled(t) then SG:SetCoreGuiEnabled(t, false); table.insert(H.core, t) end end)
		end
	end
